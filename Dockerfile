FROM mcr.microsoft.com/dotnet/sdk:10.0-noble@sha256:20ea3ff66cb468380b277c332b64cf816a385e44179a11f43fbd9385de4b0f60 AS build
WORKDIR /build/sky
COPY Coflnet.Sky.Mayor.csproj Coflnet.Sky.Mayor.csproj
RUN dotnet restore
COPY . .
RUN dotnet test
RUN dotnet publish -c release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble@sha256:482bca7e7729e4a3231f67968b91a9ae167943e8d9f1c9b3e8f4ec0216c3afeb
WORKDIR /app

COPY --from=build /app .

ENV ASPNETCORE_URLS=http://+:8080 \
    HOME=/tmp \
    TMPDIR=/tmp

RUN useradd --uid $(shuf -i 2000-65000 -n 1) app-usr
USER app-usr

ENTRYPOINT ["dotnet", "Coflnet.Sky.Mayor.dll", "--hostBuilder:reloadConfigOnChange=false"]
