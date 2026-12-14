# SurrealDB for Open Notebook, reachable only on Render's private network.
#
# The official image runs as a non-root user that can't write to a Render
# disk, so this runs it as root. The image's entrypoint (/surreal) is kept.
# SURREAL_USER and SURREAL_PASS come from render.yaml.
FROM surrealdb/surrealdb:v2.7.0

USER root

CMD ["start", "--log", "info", "rocksdb:/var/data/surreal.db"]
