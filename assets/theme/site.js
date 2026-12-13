(() => {
    // Highlight the most specific matching section, including on nested pages.
    const path = location.pathname.replace(/index\.html$/, "");
    const links = Array.from(document.querySelectorAll("header nav a"));
    const selected = links.filter(link => path.startsWith(link.pathname)).pop();
    if (selected) {
        selected.setAttribute("aria-current", path === selected.pathname ? "page" : "location");
    }

    // Use the real headers as labels when CSS stacks a wide comparison.
    // Compact grids and tables with merged cells keep their native layout.
    for (const table of document.querySelectorAll(".table-wrap > table")) {
        const head = table.tHead;
        const body = table.tBodies[0];
        if (!head || head.rows.length !== 1 || !body || body.rows.length < 2) continue;
        const labels = Array.from(head.rows[0].cells, cell => cell.textContent.trim());
        if (labels.length < 3 || table.querySelector("[rowspan], [colspan]")) continue;
        const fields = table.querySelectorAll("td:not(:first-child)");
        if (labels.length === 3 && Array.from(fields).every(cell =>
            !cell.children.length && cell.textContent.length <= 6)) continue;

        for (const field of fields) {
            field.dataset.label = labels[field.cellIndex];
        }
        table.classList.add("comparison");
    }

    const toc = document.querySelector('nav[role="doc-toc"]');
    if (!toc) return;

    const heading = toc.querySelector("h2");
    const list = toc.querySelector("ol");
    if (!heading || !list) return;

    const title = heading.textContent;
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = title;
    list.id = "outline-links";
    button.setAttribute("aria-controls", list.id);

    const wide = matchMedia("(min-width: 80rem)");
    function setOpen(open) {
        list.hidden = !open;
        button.setAttribute("aria-expanded", String(open));
    }

    function layout() {
        heading.replaceChildren(wide.matches ? title : button);
        setOpen(wide.matches);
    }

    button.addEventListener("click", () => setOpen(list.hidden));
    wide.addEventListener("change", layout);
    layout();

    // Keep the active chapter in view without scrolling the article.
    const chapters = Array.from(list.querySelectorAll('a[href^="#"]'), link => ({
        link,
        target: document.getElementById(link.hash.slice(1)),
    })).filter(chapter => chapter.target);

    let active;
    function followChapter() {
        if (!wide.matches) return;
        const current = chapters.findLast(chapter => chapter.target.getBoundingClientRect().top <= 100);
        if (current === active) return;
        active?.link.removeAttribute("aria-current");
        active = current;
        if (!active) return;
        active.link.setAttribute("aria-current", "location");
        const item = active.link.getBoundingClientRect();
        const box = toc.getBoundingClientRect();
        if (item.top < box.top || item.bottom > box.bottom) {
            toc.scrollTop += item.top - box.top - box.height / 3;
        }
    }

    addEventListener("scroll", followChapter, { passive: true });
    addEventListener("resize", followChapter);
    followChapter();
})();
