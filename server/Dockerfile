# Build from the repository root:
#   docker build -f server/Dockerfile -t licheckers-server .
FROM dart:stable AS build
WORKDIR /src
COPY packages/ packages/
COPY server/ server/
WORKDIR /src/server
RUN dart pub get && dart compile exe bin/server.dart -o /server

# A tiny image with only the compiled program.
FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /server /server
EXPOSE 8080
CMD ["/server"]
