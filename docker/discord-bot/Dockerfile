# syntax=docker/dockerfile:1

# Comments are provided throughout this file to help you get started.
# If you need more help, visit the Dockerfile reference guide at
# https://docs.docker.com/go/dockerfile-reference/

# Want to help us make this template better? Share your feedback here: https://forms.gle/ybq9Krt8jtBL3iCk7
FROM node:24.6

# Use production node environment by default.
ENV NODE_ENV production

WORKDIR /usr/src/app

# TODO: Find a way to fix this `npm install` from here. Right now the npm install has to be done first.
#   The problem is that we don't have acces to the volume in the dockerfile, 
#   so need to find a way to map package.json and package-lock.json in here.
#   the current commented out mount doesn't seem to work... because the files are not in the current directory maybe?
# Download dependencies as a separate step to take advantage of Docker's caching.
# Leverage a cache mount to /root/.npm to speed up subsequent builds.
# Leverage a bind mounts to package.json and package-lock.json to avoid having to copy them into
# into this layer.
#RUN --mount=type=bind,source=package.json,target=package.json \
#    --mount=type=bind,source=package-lock.json,target=package-lock.json \
#    --mount=type=cache,target=/root/.npm
#RUN npm install \
#    npm ci --omit=dev

# Run the application as a non-root user.
#RUN addgroup -g 1000 node && adduser -u 1000 -G node -D node
USER node

# Copy the rest of the source files into the image.
#COPY . .

# Expose the port that the application listens on.
EXPOSE 3000

# Run the application.
CMD node app.js