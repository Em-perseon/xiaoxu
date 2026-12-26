(() => {
    const collection = document.querySelector(".collection");
    const controls = collection.querySelector(".collection-tools");
    const buttons = [...controls.querySelectorAll("[data-kind]")];
    const items = [...collection.querySelectorAll(".works a")];
    const mainLinks = new Map(items.map(item => [item, item.getAttribute("href")]));
    const written = controls.querySelector("#written");
    const empty = collection.querySelector(".collection-empty");
    const pager = collection.querySelector(".collection-pages");
    const [previous, next] = pager.querySelectorAll("button");
    const limit = 12;
    const params = new URLSearchParams(location.search);
    let active = buttons.find(b => b.dataset.kind === params.get("kind")) || buttons[0];
    let page = Math.max(0, (Number.parseInt(params.get("page"), 10) || 1) - 1);
    written.checked = params.has("notes");

    function render() {
        const kind = active.dataset.kind;
        for (const button of buttons) {
            button.setAttribute("aria-pressed", String(button === active));
        }
        const results = items.filter(item =>
            (kind === "all" ? !item.hasAttribute("data-filter-only") : item.dataset.type === kind) &&
            (!written.checked || item.dataset.written === "true")
        );
        const count = Math.ceil(results.length / limit);
        page = Math.max(0, Math.min(page, count - 1));
        const visible = new Set(results.slice(page * limit, (page + 1) * limit));
        for (const item of items) {
            item.hidden = !visible.has(item);
            const review = item.dataset.review;
            item.setAttribute("href", written.checked && review ? review : mainLinks.get(item));
        }

        empty.hidden = results.length > 0;
        empty.textContent = results.length ? "" : written.checked
            ? "这个分类还没有写过手记。" : "还没有收录" + active.textContent + "。";
        pager.hidden = count <= 1;
        previous.disabled = page === 0;
        next.disabled = page + 1 >= count;
        pager.querySelector("span").textContent = count ? (page + 1) + " / " + count : "";

        // Keep filters and the page when readers return from an entry.
        const url = new URL(location.href);
        for (const [key, value] of [
            ["kind", kind === "all" ? null : kind],
            ["notes", written.checked ? "1" : null],
            ["page", page === 0 ? null : page + 1]
        ]) {
            if (value == null) url.searchParams.delete(key);
            else url.searchParams.set(key, value);
        }
        if (url.href !== location.href) history.replaceState(history.state, "", url);
    }

    for (const button of buttons) {
        button.addEventListener("click", () => {
            active = button;
            page = 0;
            render();
        });
    }
    written.addEventListener("change", () => {
        page = 0;
        render();
    });
    for (const button of [previous, next]) {
        button.addEventListener("click", () => {
            page += button === previous ? -1 : 1;
            render();
            controls.scrollIntoView({block: "start"});
            collection.querySelector(".works a:not([hidden])")?.focus({preventScroll: true});
        });
    }
    render();
    controls.hidden = false;
})();
