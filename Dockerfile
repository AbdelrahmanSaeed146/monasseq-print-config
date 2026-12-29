FROM gotenberg/gotenberg@sha256:ce2fc1d0a43de0ecc6bbaa2d1ec7b3df06384408dd74f5826c33eedfa4dec7ab
USER root
# Keep Arabic, Syriac, Latin and the standard metric-compatible office fonts.
RUN python3 -c "from pathlib import Path; root=Path('/usr/share/fonts'); [f.unlink() for f in root.rglob('*') if f.is_file() and 'noto' in f.parts and not any(n in f.name for n in ['Arabic','Syriac','NotoSans-','NotoSerif-'])]" && fc-cache -f
ENV MAX_CONCURRENCY=1 OMP_NUM_THREADS=1 GOMAXPROCS=1 MALLOC_ARENA_MAX=2 GOMEMLIMIT=48MiB SAL_DISABLE_OPENCL=1 SAL_USE_VCLPLUGIN=svp
USER gotenberg
RUN printf 'Test' >/tmp/start.txt && libreoffice -env:UserInstallation=file:///tmp/office-check --headless --convert-to pdf --outdir /tmp /tmp/start.txt && test -s /tmp/start.pdf
ENV CHROMIUM_DISABLE_ROUTES=true PDFENGINES_DISABLE_ROUTES=true WEBHOOK_DISABLE=true API_DISABLE_DOWNLOAD_FROM=true LIBREOFFICE_DENY_PRIVATE_IPS=true LIBREOFFICE_DENY_PUBLIC_IPS=true LIBREOFFICE_ENABLE_MACROS=false API_ENABLE_BASIC_AUTH=true
