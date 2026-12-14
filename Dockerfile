# Open Notebook on Render.
#
# Runs the official image unchanged, with a small start script that fills in
# Render-specific settings (see render-start.sh).
FROM lfnovo/open_notebook:1.16.0

COPY render-start.sh /app/render-start.sh

# Setting ENTRYPOINT clears the image's CMD, so it's repeated here.
ENTRYPOINT ["/app/render-start.sh"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
