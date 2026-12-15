(() => {
    // A fresh visit can be denied sound until the reader interacts with the page.
    function playOnEntry(audio) {
        const hint = audio.parentElement.querySelector(".playback-hint");

        function clear() {
            hint.hidden = true;
            document.removeEventListener("pointerup", onInteraction);
            document.removeEventListener("keydown", onInteraction);
        }

        function onInteraction(event) {
            if (event.target.closest("audio, a, button, summary, [contenteditable]")) return;
            if (event.type === "pointerup" && (!event.isPrimary || event.button !== 0)) return;
            if (event.type === "keydown" && !["Enter", " "].includes(event.key)) return;
            if (audio.paused) play();
        }

        function play() {
            audio.play().catch(error => {
                if (error.name !== "NotAllowedError" || !audio.isConnected || !audio.paused) return;
                hint.hidden = false;
                document.addEventListener("pointerup", onInteraction);
                document.addEventListener("keydown", onInteraction);
            });
        }

        // Stop listening as soon as playback begins, including via native controls.
        audio.addEventListener("play", clear, { once: true });
        play();
        return clear;
    }

    const player = document.querySelector(".review-soundtrack audio");
    if (player) playOnEntry(player);

    // Keep the cover click and play() in the same user gesture, even in WebKit.
    // Only prepare the review markup. The inert template loads no audio on the shelf.
    async function prepare(link) {
        const url = new URL(link.href);
        const response = await fetch(url);
        if (!response.ok) return;
        const template = document.createElement("template");
        template.innerHTML = await response.text();
        const section = template.content.querySelector("section");
        if (!section?.querySelector(".review-soundtrack audio")) return;
        section.querySelectorAll("script").forEach(script => script.remove());

        const shelf = link.closest("section");
        const shelfTitle = document.title;
        const title = template.content.querySelector("title").textContent;
        let detail, audio, clear;
        function showReview() {
            detail = document.importNode(section, true);
            audio = detail.querySelector(".review-soundtrack audio");
            shelf.replaceWith(detail);
            document.title = title;
            clear = playOnEntry(audio);
        }

        link.addEventListener("click", event => {
            if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey ||
                event.shiftKey || event.altKey || link.target) return;
            history.pushState(null, "", url);
            event.preventDefault();
            showReview();
            window.scrollTo(0, 0);
            if (event.detail === 0) {
                const heading = detail.querySelector("h2");
                heading.tabIndex = -1;
                heading.focus({ preventScroll: true });
            }
        });

        window.addEventListener("popstate", () => {
            if (location.pathname === url.pathname && shelf.isConnected) {
                showReview();
            } else if (location.pathname !== url.pathname && detail?.isConnected) {
                clear();
                audio.pause();
                detail.replaceWith(shelf);
                document.title = shelfTitle;
                link.focus({ preventScroll: true });
            }
        });
    }

    for (const link of document.querySelectorAll(".series-shelf a[data-soundtrack]")) {
        // If prefetch fails or the reader clicks first, the normal link still works.
        prepare(link).catch(() => {});
    }
})();
