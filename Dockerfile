# ================================================================
# Dockerfile
# ----------------------------------------------------------------
# This is a "multi-stage" build. That means we use TWO images:
#   1. A "build" image that has Maven + JDK, used only to compile
#      our Java code into a .jar file.
#   2. A "runtime" image that is small and only has Java (JRE),
#      used to actually run the app.
#
# Why do it this way? Because Maven, source code, and build tools
# are NOT needed to run the app — they just make the final image
# bigger. Multi-stage builds keep the final image small and clean.
# ================================================================

# ---- Stage 1: Build the app -------------------------------------
# Start from an image that already has Maven and Java 17 installed.
FROM maven:3.9-eclipse-temurin-17 AS build

# Set the working directory inside the container.
# All following commands run from here.
WORKDIR /build

# Copy just the pom.xml first (not the code yet).
# This lets Docker cache the downloaded dependencies,
# so future builds are faster if only the code changes.
COPY pom.xml .
RUN mvn dependency:go-offline

# Now copy the actual source code.
COPY src ./src

# Build the project into a .jar file (skip tests to build faster).
RUN mvn clean package -DskipTests


# ---- Stage 2: Run the app ----------------------------------------
# A much smaller image that only contains Java (no Maven, no source code).
FROM eclipse-temurin:17-jre-alpine AS runtime

# Set working directory for the running app.
WORKDIR /app

# Copy ONLY the built .jar file from the "build" stage above.
COPY --from=build /build/target/app.jar app.jar

# Tell Docker which port the app listens on (for documentation/tools).
EXPOSE 8080

# The command that runs when the container starts.
ENTRYPOINT ["java", "-jar", "app.jar"]
