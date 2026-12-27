ARG RSPAMD_VERSION
FROM rspamd/rspamd:${RSPAMD_VERSION}

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends logrotate \
    && apt-get -q clean \
    && rm -rf /var/lib/apt/lists/* /var/log/apt/*.log /var/log/dpkg.log

COPY plugins.d /etc/rspamd/plugins.d
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
COPY milter-health.sh /usr/local/bin/milter-health.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh /usr/local/bin/milter-health.sh

# The entrypoint writes override.d/logging.inc to point rspamd at a file when
# file logging is requested; make the dir writable by the runtime UID.
RUN chown 11333:11333 /etc/rspamd/override.d

USER 11333:11333

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["/usr/bin/rspamd", "-f"]
