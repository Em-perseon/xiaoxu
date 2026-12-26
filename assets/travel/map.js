(() => {
    const svg = document.querySelector(".travel-map");
    const areas = new Map(Array.from(svg.querySelectorAll(".land"), path => [path.dataset.code, path]));
    const layers = new Map(Array.from(svg.querySelectorAll("[data-layer]"), g => [g.dataset.layer, g]));
    const provincePicker = document.querySelector("#province-picker");
    const cityPicker = document.querySelector("#city-picker");
    const picker = document.querySelector("#region-picker");
    const china = document.querySelector("#show-china");
    const world = document.querySelector("#show-world");
    const back = document.querySelector("#back-china");
    const heading = document.querySelector("#region-title");
    const empty = document.querySelector("#no-memories");
    const memories = [...document.querySelectorAll(".memory")];
    const label = document.querySelector(".map-label");
    const zoomIn = document.querySelector("#zoom-in");
    const zoomOut = document.querySelector("#zoom-out");
    const width = 1000;
    let height = 670;
    let layer = layers.get("CN");
    let selected;
    const maxZoom = 12;
    let zoom = 1;
    let cx = width / 2;
    let cy = height / 2;
    let drag;
    let zoomTarget;

    for (const memory of memories) {
        const {country, province, region} = memory.dataset;
        for (const code of [country, province, region]) areas.get(code)?.classList.add("visited");
    }

    // Keep place names legible and omit colliding labels on smaller screens.
    function layoutNames() {
        if (!layer || layer.dataset.layer === "world") return;
        const unit = width / svg.clientWidth / zoom;
        const size = Math.max(12 * unit, Math.min(17, 15 * unit));
        layer.style.fontSize = size + "px";
        const boxes = [];
        const names = [...layer.querySelectorAll("[data-for]")];
        function priority(node) {
            const path = areas.get(node.dataset.for);
            return path === selected ? 2 : Number(path.classList.contains("visited"));
        }
        names.sort((a, b) => priority(b) - priority(a));
        for (const node of names) {
            const path = areas.get(node.dataset.for);
            const x = Number(path.dataset.x), y = Number(path.dataset.y);
            const w = node.textContent.length * size / 2;
            const overlap = boxes.some(b => Math.abs(x - b.x) < w + b.w + size * 0.3
                && Math.abs(y - b.y) < size * 1.18);
            const marked = priority(node) > 0;
            const hide = overlap || (!marked && Number(node.dataset.radius) < size * 0.62);
            node.style.display = hide ? "none" : "";
            node.classList.toggle("marked", marked);
            node.classList.toggle("chosen", path === selected);
            if (!hide) boxes.push({x, y, w});
        }
    }
    new ResizeObserver(layoutNames).observe(svg);

    function frame(factor, x, y) {
        const previous = zoom;
        zoom = Math.max(1, Math.min(maxZoom, factor));
        const w = width / zoom;
        const h = height / zoom;
        cx = Math.max(w / 2, Math.min(width - w / 2, x));
        cy = Math.max(h / 2, Math.min(height - h / 2, y));
        svg.setAttribute("viewBox", [cx - w / 2, cy - h / 2, w, h].join(" "));
        svg.classList.toggle("zoomed", zoom > 1);
        zoomOut.disabled = zoom === 1;
        zoomIn.disabled = zoom === maxZoom;
        if (previous !== zoom) layoutNames();
        label.hidden = true;
    }

    function showLayer(id) {
        layer.classList.remove("active");
        layer = layers.get(id);
        layer.classList.add("active");
        const global = id === "world";
        height = global ? 535 : 670;
        svg.style.aspectRatio = width + " / " + height;
        const name = global ? "世界" : id === "CN" ? "中国" : areas.get(id).dataset.name;
        svg.setAttribute("aria-label", name + "地图，也可通过选择框浏览手记");
        world.setAttribute("aria-pressed", String(global));
        china.setAttribute("aria-pressed", String(!global));
        picker.hidden = !global;
        provincePicker.hidden = global;
        cityPicker.hidden = global || id === "CN";
        document.querySelector("#world-credit").hidden = !global;
        document.querySelector("#china-credit").hidden = global;
        if (!cityPicker.hidden) {
            cityPicker.replaceChildren(new Option("全部城市", id));
            for (const path of layer.querySelectorAll(".land")) {
                cityPicker.add(new Option(path.dataset.name, path.dataset.code));
            }
        }
    }

    function select(code) {
        if (code !== "world" && !areas.has(code)) code = "CN";
        const area = areas.get(code);
        const parent = area?.parentNode.dataset.layer;
        const layerId = layers.has(code) ? code : parent;
        const global = layerId === "world";
        const changed = layer.dataset.layer !== layerId;
        if (changed) showLayer(layerId);
        selected?.classList.remove("selected");
        selected = area?.parentNode === layer ? area : null;
        selected?.classList.add("selected");
        zoomTarget = selected;
        const province = parent === "CN" ? code : layerId;
        provincePicker.value = global ? "CN" : province;
        cityPicker.value = code;
        picker.value = global ? code : "world";
        back.hidden = global || code === "CN";
        label.hidden = true;
        if (changed || !selected) frame(1, width / 2, height / 2);
        else if (zoom > 1) resize(zoom);
        layoutNames();

        const name = area?.dataset.name;
        heading.textContent = !area || code === "CN" ? "旅行手记"
            : !global && province !== code ? areas.get(province).dataset.name + " · " + name : name;
        for (const note of memories) {
            const data = note.dataset;
            note.hidden = code !== "world" && ![data.country, data.province, data.region].includes(code);
        }
        empty.hidden = memories.some(note => !note.hidden);
        empty.textContent = memories.length ? "这里还没有留下旅行手记。" : "还没有写下第一篇游记。";
        const url = new URL(location.href);
        if (code === "CN") url.searchParams.delete("region");
        else url.searchParams.set("region", code);
        if (url.href !== location.href) history.replaceState(history.state, "", url);
    }

    function resize(factor) {
        // Use the original point again if the previous view hit the map edge.
        if (zoomTarget) frame(factor, Number(zoomTarget.dataset.x), Number(zoomTarget.dataset.y));
        else frame(factor, cx, cy);
    }

    for (const menu of [picker, provincePicker, cityPicker]) {
        menu.addEventListener("change", () => select(menu.value));
    }
    china.addEventListener("click", () => select("CN"));
    back.addEventListener("click", () => select("CN"));
    world.addEventListener("click", () => select("world"));
    zoomIn.addEventListener("click", () => resize(zoom * 2));
    zoomOut.addEventListener("click", () => resize(zoom === maxZoom ? 8 : zoom / 2));
    document.querySelector("#reset-map").addEventListener("click", () => {
        select(layer.dataset.layer === "world" ? "world" : "CN");
    });

    // A short tap selects a region. A drag after zooming pans instead.
    svg.addEventListener("pointerdown", e => {
        if (!e.isPrimary || e.button !== 0) return;
        const code = e.target.dataset.code || e.target.dataset.for;
        drag = {id: e.pointerId, x: e.clientX, y: e.clientY, cx, cy, code};
        if (zoom > 1) svg.setPointerCapture(e.pointerId);
    });
    svg.addEventListener("pointermove", e => {
        const bounds = svg.getBoundingClientRect();
        if (drag && drag.id === e.pointerId) {
            const dx = e.clientX - drag.x, dy = e.clientY - drag.y;
            if (Math.hypot(dx, dy) > 5) drag.moved = true;
            if (zoom > 1 && drag.moved) {
                zoomTarget = null;
                svg.classList.add("dragging");
                const unit = width / bounds.width / zoom;
                frame(zoom, drag.cx - dx * unit, drag.cy - dy * unit);
            }
            return;
        }
        const name = e.target.dataset.name || areas.get(e.target.dataset.for)?.dataset.name;
        label.hidden = !name || e.pointerType === "touch";
        if (label.hidden) return;
        label.textContent = name;
        const pad = label.offsetWidth / 2;
        label.style.left = Math.max(pad, Math.min(bounds.width - pad, e.clientX - bounds.left)) + "px";
        label.style.top = (e.clientY - bounds.top) + "px";
    });
    function finish() {
        svg.classList.remove("dragging");
        drag = null;
    }
    svg.addEventListener("pointerup", e => {
        if (drag?.id !== e.pointerId) return;
        if (!drag.moved) select(drag.code || layer.dataset.layer);
        finish();
    });
    svg.addEventListener("pointercancel", finish);
    svg.addEventListener("pointerleave", () => {
        label.hidden = true;
        if (zoom === 1) finish();
    });

    select(new URLSearchParams(location.search).get("region"));
})();
