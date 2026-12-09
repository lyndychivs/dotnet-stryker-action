FROM mcr.microsoft.com/dotnet/sdk:10.0.405 AS sdk10

FROM mcr.microsoft.com/dotnet/sdk:11.0.101

LABEL org.opencontainers.image.source="https://github.com/lyndychivs/dotnet-stryker-action"
LABEL org.opencontainers.image.description="GitHub Action for mutation testing with Stryker.NET via Docker"
LABEL org.opencontainers.image.licenses="MIT"

# Add the .NET 10 SDK and runtimes alongside .NET 11. These folders are
# versioned, so nothing from 11 is overwritten. Don't copy the root `dotnet`
# muxer: the 11 host resolves the 10 SDK and runtimes.
# A repo's global.json selects the SDK; without one, the newest SDK is used.
COPY --from=sdk10 /usr/share/dotnet/sdk/ /usr/share/dotnet/sdk/
COPY --from=sdk10 /usr/share/dotnet/shared/ /usr/share/dotnet/shared/
COPY --from=sdk10 /usr/share/dotnet/packs/ /usr/share/dotnet/packs/
COPY --from=sdk10 /usr/share/dotnet/sdk-manifests/ /usr/share/dotnet/sdk-manifests/
COPY --from=sdk10 /usr/share/dotnet/templates/ /usr/share/dotnet/templates/

RUN apt-get update \
    && apt-get install -y --no-install-recommends jq \
    && rm -rf /var/lib/apt/lists/*

# The dotnet-stryker version lives in the tool manifest so Dependabot can update it.
RUN --mount=type=bind,source=.config/dotnet-tools.json,target=/tmp/dotnet-tools.json \
    version=$(jq -er '.tools["dotnet-stryker"].version' /tmp/dotnet-tools.json) \
    && dotnet tool install -g dotnet-stryker --version "${version}"

COPY --chmod=755 entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
