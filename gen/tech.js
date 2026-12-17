// Tech tree diagram: pan, zoom and per-node research-cost tips.
// Without JavaScript the diagram simply scrolls at full size.
(() => {
  for (const fig of document.querySelectorAll('.ttree')) {
    const view = fig.querySelector('.tt-view'), world = fig.querySelector('.tt-world'), tip = fig.querySelector('.tt-tip');
    const tips = new Map([...fig.querySelectorAll('.tt-tips [data-i]')].map(d => [d.dataset.i, d.innerHTML]));
    const W = world.offsetWidth, H = world.offsetHeight;
    let s = 1, tx = 0, ty = 0;
    fig.classList.add('live');
    const MIN = () => Math.min(0.25, fitScale()), MAX = 3;
    function fitScale() { return Math.min(view.clientWidth / W, view.clientHeight / H); }
    function clamp() {
      const vw = view.clientWidth, vh = view.clientHeight, m = 60;
      tx = W * s < vw ? (vw - W * s) / 2 : Math.min(m, Math.max(vw - W * s - m, tx));
      ty = H * s < vh ? (vh - H * s) / 2 : Math.min(m, Math.max(vh - H * s - m, ty));
    }
    function apply() { clamp(); world.style.transform = `translate(${tx}px,${ty}px) scale(${s})`; }
    function zoomAt(f, cx, cy) {
      const ns = Math.min(MAX, Math.max(MIN(), s * f));
      tx = cx - (cx - tx) * ns / s; ty = cy - (cy - ty) * ns / s; s = ns; apply();
    }
    function fit() { s = fitScale(); tx = ty = 0; apply(); }
    fit();

    const pts = new Map();
    let moved = false, pinch = null;
    view.addEventListener('pointerdown', e => {
      if (e.button !== 0 || e.target.closest('.tt-tools')) return;
      // capture on the pressed element: a tap still clicks its link, and a release outside still ends the gesture
      e.target.setPointerCapture(e.pointerId);
      pts.set(e.pointerId, [e.clientX, e.clientY]); moved = false;
      if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch = { d: Math.hypot(a[0] - b[0], a[1] - b[1]), s }; }
    });
    view.addEventListener('pointermove', e => {
      const p = pts.get(e.pointerId);
      if (!p) return showTip(e);
      const dx = e.clientX - p[0], dy = e.clientY - p[1];
      if (!moved && Math.hypot(dx, dy) < 4) return;
      if (!moved) { moved = true; view.classList.add('grabbing'); tip.hidden = true; }
      pts.set(e.pointerId, [e.clientX, e.clientY]);
      if (pts.size === 2 && pinch) {
        const [a, b] = [...pts.values()], r = view.getBoundingClientRect();
        zoomAt(pinch.s * Math.hypot(a[0] - b[0], a[1] - b[1]) / pinch.d / s, (a[0] + b[0]) / 2 - r.left, (a[1] + b[1]) / 2 - r.top);
      } else if (pts.size === 1) { tx += dx; ty += dy; apply(); }
    });
    const up = e => { pts.delete(e.pointerId); if (pts.size < 2) pinch = null; if (!pts.size) view.classList.remove('grabbing'); };
    for (const t of ['pointerup', 'pointercancel', 'lostpointercapture']) view.addEventListener(t, up);
    // a drag that started on a node must not follow its link; keyboard activation (detail 0) always does
    view.addEventListener('click', e => { if (moved && e.detail > 0) e.preventDefault(); moved = false; }, true);
    view.addEventListener('wheel', e => {
      const r = view.getBoundingClientRect();
      if (e.ctrlKey || e.metaKey) { e.preventDefault(); zoomAt(Math.exp(-e.deltaY * 0.01), e.clientX - r.left, e.clientY - r.top); }
      else if (fig.classList.contains('expanded')) { e.preventDefault(); tx -= e.deltaX; ty -= e.deltaY; apply(); }
    }, { passive: false });
    view.addEventListener('keydown', e => {
      const step = 60, k = e.key;
      if (k === '+' || k === '=') zoomAt(1.25, view.clientWidth / 2, view.clientHeight / 2);
      else if (k === '-') zoomAt(0.8, view.clientWidth / 2, view.clientHeight / 2);
      else if (k.startsWith('Arrow') && e.target === view) { tx -= k === 'ArrowRight' ? step : k === 'ArrowLeft' ? -step : 0; ty -= k === 'ArrowDown' ? step : k === 'ArrowUp' ? -step : 0; apply(); }
      else if (k === 'Escape' && fig.classList.contains('expanded')) expand(false);
      else return;
      e.preventDefault();
    });

    function expand(on) {
      fig.classList.toggle('expanded', on); document.documentElement.classList.toggle('tt-lock', on);
      requestAnimationFrame(fit);
    }
    fig.querySelector('.tt-tools').addEventListener('click', e => {
      const b = e.target.closest('button'); if (!b) return;
      if (b.dataset.z) zoomAt(b.dataset.z > 0 ? 1.25 : 0.8, view.clientWidth / 2, view.clientHeight / 2);
      else if ('fit' in b.dataset) fit();
      else if ('expand' in b.dataset) expand(!fig.classList.contains('expanded'));
    });
    addEventListener('resize', apply);

    function place(node, x, y) {
      tip.innerHTML = tips.get(node.dataset.i) ?? ''; tip.hidden = false;
      const r = view.getBoundingClientRect();
      const left = Math.min(x - r.left + 14, view.clientWidth - tip.offsetWidth - 6), top = y - r.top + 16;
      tip.style.left = Math.max(6, left) + 'px';
      tip.style.top = (top + tip.offsetHeight > view.clientHeight ? y - r.top - tip.offsetHeight - 10 : top) + 'px';
    }
    function showTip(e) { const n = e.target.closest('.tt-node'); if (n) place(n, e.clientX, e.clientY); else tip.hidden = true; }
    view.addEventListener('pointerleave', () => { tip.hidden = true; });
    view.addEventListener('focusin', e => { const n = e.target.closest('.tt-node'); if (!n) return; const b = n.getBoundingClientRect(); place(n, b.right, b.top); });
    view.addEventListener('focusout', () => { tip.hidden = true; });
  }
})();
