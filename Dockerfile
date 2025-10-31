FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
USER app
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

FROM mcr.microsoft.com/dotnet/SDK:8.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src
COPY ["APITEMPODIO/APITEMPODIO.csproj", "APITEMPODIO/"]
RUN dotnet restore "./APITEMPODIO/APITEMPODIO.csproj"
COPY . .
WORKDIR "/src/APITEMPODIO"
RUN dotnet build "./APITEMPODIO.csproj" -c $BUILD_CONFIGURATION -o /app/build

FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "./APITEMPODIO.csproj" -c $BUILD_CONFIGURATION -o /app/build /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "APITEMPODIO.dll"]