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
    const visits = [...document.querySelectorAll(".visit")];
    const visitGroups = document.querySelectorAll(".visit-group");
    const count = document.querySelector("#visit-count");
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

    // The two map files use different codes for Hong Kong and Macao.
    const worldCode = {810000: "HK", 820000: "MO"};
    const foreignCities = new Map();
    for (const record of [...visits, ...memories]) {
        const {country, province, region, city} = record.dataset;
        for (const code of [country, province, region, worldCode[region]]) {
            if (code) areas.get(code)?.classList.add("visited");
        }
        if (city) {
            if (!foreignCities.has(country)) foreignCities.set(country, new Set());
            foreignCities.get(country).add(city);
        }
    }

    // Coastal labels use [x, y] in em and an optional minimum map font size.
    const offsets = {
        "120000": [2.1, 0.1], "310000": [1.8, -0.6], "320000": [2.35, -1.6, 20],
        "810000": [1.65, 0.5], "820000": [-0.55, 1.35], GB: [-1.7, -0.4],
    };
    function layoutNames() {
        if (!layer) return;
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
            const px = Number(path.dataset.x), py = Number(path.dataset.y);
            const marked = priority(node) > 0;
            const placement = marked && offsets[node.dataset.for];
            const offset = placement && size >= (placement[2] ?? 0) && placement;
            let x = px + (offset ? offset[0] * size : 0);
            let y = py + (offset ? offset[1] * size : 0);
            const w = node.textContent.length * size / 2;
            const overlaps = (tx, ty) => boxes.some(b => Math.abs(tx - b.x) < w + b.w + size * 0.2
                && Math.abs(ty - b.y) < size * 1.1);
            // Keep nearby visited places readable before dropping a label on phones.
            if (marked && !offset && overlaps(x, y)) {
                const shifts = [
                    [0, -0.3], [0, 0.3], [-0.4, 0], [0.4, 0],
                    [0, -0.55], [0, 0.55], [-0.8, 0], [0.8, 0],
                ];
                const shift = shifts.find(([dx, dy]) => !overlaps(px + dx * size, py + dy * size));
                if (shift) {
                    x += shift[0] * size;
                    y += shift[1] * size;
                }
            }
            const hide = overlaps(x, y) || (!marked && Number(node.dataset.radius) < size * 0.62);
            node.setAttribute("x", x);
            node.setAttribute("y", y);
            node.classList.toggle("outside", Boolean(offset));
            const leader = placement && layer.querySelector('[data-leader="' + node.dataset.for + '"]');
            if (offset) {
                const line = leader || document.createElementNS(svg.namespaceURI, "line");
                line.dataset.leader = node.dataset.for;
                line.setAttribute("x1", px);
                line.setAttribute("y1", py);
                line.setAttribute("x2", x);
                line.setAttribute("y2", y);
                line.style.display = hide ? "none" : "";
                if (!line.parentNode) node.before(line);
            } else if (leader) leader.remove();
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

    function select(code, city = "") {
        if (code !== "world" && !areas.has(code)) code = "CN";
        const area = areas.get(code);
        const parent = area?.parentNode.dataset.layer;
        const layerId = layers.has(code) ? code : parent;
        const global = layerId === "world";
        const changed = layer.dataset.layer !== layerId;
        if (changed) showLayer(layerId);
        const cities = foreignCities.get(code);
        if (!cities?.has(city)) city = "";
        if (global) {
            cityPicker.hidden = !cities;
            cityPicker.replaceChildren(new Option("全部城市", ""));
            for (const name of cities || []) cityPicker.add(new Option(name, name));
        }
        selected?.classList.remove("selected");
        selected = area?.parentNode === layer ? area : null;
        selected?.classList.add("selected");
        zoomTarget = selected;
        const province = parent === "CN" ? code : layerId;
        provincePicker.value = global ? "CN" : province;
        cityPicker.value = global ? city : code;
        picker.value = global ? code : "world";
        back.hidden = global || code === "CN";
        label.hidden = true;
        if (changed || !selected) frame(1, width / 2, height / 2);
        else if (zoom > 1) resize(zoom);
        layoutNames();

        const name = area?.dataset.name;
        heading.textContent = !area || code === "CN" ? "去过的地方"
            : city ? name + " · " + city
            : !global && province !== code ? areas.get(province).dataset.name + " · " + name : name;
        function matches({dataset: data}) {
            return code === "world" || (!city || data.city === city) &&
                [data.country, data.province, data.region, worldCode[data.region]].includes(code);
        }
        const visible = visits.filter(matches);
        const region = visible[0]?.dataset.region;
        const single = visible.length === 1 && (city !== "" || region === code || worldCode[region] === code);
        if (single && visible[0].dataset.place) heading.textContent += " · " + visible[0].dataset.place;
        for (const visit of visits) visit.hidden = single || !matches(visit);
        for (const group of visitGroups) {
            group.hidden = !group.querySelector(".visit:not([hidden])");
            group.querySelector(".visit-country").hidden = code !== "world";
        }
        count.textContent = visible.length && !single ? visible.length + " 处" : "";
        for (const note of memories) note.hidden = !matches(note);
        const hasNotes = memories.some(note => !note.hidden);
        document.querySelector(".memories").hidden = !hasNotes;
        empty.hidden = visible.length > 0 || hasNotes;
        empty.textContent = "这里还没有留下足迹。";
        const url = new URL(location.href);
        if (code === "CN") url.searchParams.delete("region");
        else url.searchParams.set("region", code);
        if (city) url.searchParams.set("city", city);
        else url.searchParams.delete("city");
        if (url.href !== location.href) history.replaceState(history.state, "", url);
    }

    function resize(factor) {
        // Use the original point again if the previous view hit the map edge.
        if (zoomTarget) frame(factor, Number(zoomTarget.dataset.x), Number(zoomTarget.dataset.y));
        else frame(factor, cx, cy);
    }

    for (const menu of [picker, provincePicker]) {
        menu.addEventListener("change", () => select(menu.value));
    }
    cityPicker.addEventListener("change", () => {
        if (layer.dataset.layer === "world") select(picker.value, cityPicker.value);
        else select(cityPicker.value);
    });
    document.querySelector(".footprints").addEventListener("click", event => {
        const link = event.target.closest("a");
        if (!link || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
        event.preventDefault();
        const params = new URL(link.href).searchParams;
        select(params.get("region"), params.get("city"));
    });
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

    const params = new URLSearchParams(location.search);
    select(params.get("region"), params.get("city"));
})();
