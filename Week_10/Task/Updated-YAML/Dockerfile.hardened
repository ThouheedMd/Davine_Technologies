# Hardened image for the CI/CD app
# Pin an exact version (and ideally a digest) so builds are reproducible.
FROM node:20-alpine

WORKDIR /app

# Install only production dependencies; no dev tools in the final image
COPY --chown=node:node package*.json ./
RUN npm install --omit=dev && npm cache clean --force

COPY --chown=node:node app.js ./

ENV NODE_ENV=production PORT=3000
EXPOSE 3000

# Run as a non-root user
USER node

# Container-level health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "app.js"]
