ARG APP_IMAGE=avoidd/opros@sha256:0007745fe51e8ff5f08eaeb87c3b189b08e9f1e785d334dbe1cf1c20b46a679b
FROM ${APP_IMAGE}

# The source server only contains this production image, not the original
# TypeScript/React sources. Pinning its digest makes deployments reproducible.
