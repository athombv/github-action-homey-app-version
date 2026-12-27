FROM node:lts-alpine
RUN apk add --no-cache jq
RUN npm install --global --ignore-scripts --no-audit --no-fund homey@4.10.0-beta.0
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
