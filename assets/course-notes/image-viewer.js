(() => {
  const images = [...document.querySelectorAll('.course-note img[alt], .guide-roadmap img[alt]')]
    .filter(image => image.alt.trim());
  if (!images.length) return;

  const dialog = document.createElement('dialog');
  dialog.className = 'course-image-viewer';
  dialog.setAttribute('aria-label', '查看图片大图');
  dialog.innerHTML = `
    <div class="course-image-toolbar">
      <span>图片大图</span>
      <button type="button" data-zoom aria-pressed="false">放大 2×</button>
      <button type="button" data-close aria-label="关闭大图">关闭 ×</button>
    </div>
    <div class="course-image-stage" tabindex="0" aria-label="图片区域，放大后可滚动查看">
      <img alt="">
    </div>
    <p class="course-image-caption"></p>`;
  document.body.append(dialog);
  const enlarged = dialog.querySelector('img');
  const stage = dialog.querySelector('.course-image-stage');
  const zoom = dialog.querySelector('[data-zoom]');
  const close = dialog.querySelector('[data-close]');
  const caption = dialog.querySelector('.course-image-caption');
  let trigger;
  let diagramWidth = 0;
  let priorOverflow;

  function resetZoom() {
    zoom.setAttribute('aria-pressed', 'false');
    zoom.textContent = diagramWidth ? '放大' : '放大 2×';
    enlarged.style.width = '';
    stage.classList.remove('is-zoomed');
    stage.scrollTo(0, 0);
  }

  function zoomIn() {
    const fittedWidth = enlarged.getBoundingClientRect().width;
    stage.classList.add('is-zoomed');
    enlarged.style.width = Math.max(fittedWidth * 2, diagramWidth) + 'px';
    zoom.setAttribute('aria-pressed', 'true');
    zoom.textContent = '适应窗口';
  }

  for (const image of images) {
    if (image.closest('a, button')) continue;
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'course-image-trigger';
    button.setAttribute('aria-label', `点击放大：${image.alt}`);
    button.setAttribute('aria-haspopup', 'dialog');
    button.title = '点击查看大图';
    image.replaceWith(button);
    button.append(image);
    button.addEventListener('click', () => {
      trigger = button;
      diagramWidth = image.closest('.guide-roadmap') ? image.naturalWidth : 0;
      dialog.classList.toggle('roadmap-viewer', diagramWidth > 0);
      dialog.querySelector('.course-image-toolbar span').textContent = diagramWidth ? '专题全景图' : '图片大图';
      enlarged.src = image.currentSrc || image.src;
      enlarged.alt = image.alt;
      caption.textContent = image.alt;
      resetZoom();
      priorOverflow = document.body.style.overflow;
      document.body.style.overflow = 'hidden';
      dialog.showModal();
      // On phones a fitted diagram would barely be larger than the preview.
      if (diagramWidth && stage.clientWidth < 760) zoomIn();
      close.focus();
    });
  }

  zoom.addEventListener('click', () => {
    if (zoom.getAttribute('aria-pressed') === 'true') return resetZoom();
    zoomIn();
  });
  close.addEventListener('click', () => dialog.close());
  dialog.addEventListener('click', event => {
    if (event.target === dialog) dialog.close();
  });
  dialog.addEventListener('close', () => {
    document.body.style.overflow = priorOverflow;
    resetZoom();
    trigger?.focus({ preventScroll: true });
  });
})();
