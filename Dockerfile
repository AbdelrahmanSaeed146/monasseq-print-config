FROM gotenberg/gotenberg@sha256:ce2fc1d0a43de0ecc6bbaa2d1ec7b3df06384408dd74f5826c33eedfa4dec7ab
USER root
# Keep Arabic, Syriac, Latin and the standard metric-compatible office fonts.
RUN python3 -c "from pathlib import Path; root=Path('/usr/share/fonts'); [f.unlink() for f in root.rglob('*') if f.is_file() and 'noto' in f.parts and not any(n in f.name for n in ['Arabic','Syriac','NotoSans-','NotoSerif-'])]" && fc-cache -f
ENV MAX_CONCURRENCY=1 OMP_NUM_THREADS=1 GOMAXPROCS=1 MALLOC_ARENA_MAX=2 GOMEMLIMIT=48MiB SAL_DISABLE_OPENCL=1 SAL_USE_VCLPLUGIN=svp
USER gotenberg
RUN printf 'Test' >/tmp/start.txt && libreoffice -env:UserInstallation=file:///tmp/office-check --headless --convert-to pdf --outdir /tmp /tmp/start.txt && test -s /tmp/start.pdf
ENV CHROMIUM_DISABLE_ROUTES=true PDFENGINES_DISABLE_ROUTES=true WEBHOOK_DISABLE=true API_DISABLE_DOWNLOAD_FROM=true LIBREOFFICE_DENY_PRIVATE_IPS=true LIBREOFFICE_DENY_PUBLIC_IPS=true LIBREOFFICE_ENABLE_MACROS=false API_ENABLE_BASIC_AUTH=true
ENV OMP_THREAD_LIMIT=1 OPENBLAS_NUM_THREADS=1 SAL_NUM_THREADS=1 TBB_NUM_THREADS=1
# Limit per-thread stacks. Track only aggregate memory and process sizes at startup.
CMD ["/bin/sh","-c","ulimit -s 2048; (for i in $(seq 1 16); do cat /sys/fs/cgroup/memory.current 2>/dev/null; ps -eo comm,rss,nlwp --sort=-rss | head -5; sleep 1; done) & exec gotenberg"]
USER root
RUN printf '%s\n' '#!/bin/sh' 'ulimit -d 300000' 'exec /usr/lib/libreoffice/program/soffice.bin "$@"' > /usr/local/bin/run-writer && chmod 755 /usr/local/bin/run-writer
USER gotenberg
ENV LIBREOFFICE_BIN_PATH=/usr/local/bin/run-writer PORT=3000

