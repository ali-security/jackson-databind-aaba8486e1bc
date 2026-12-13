# Sourced by .travis.yml (before_install) and .github/workflows/seal-build.yml.
# - SEAL_JDK=7: Travis has no openjdk7 any more, so install Zulu 7 and point
#   JAVA_HOME at it (reusing the base JDK 8 cacerts, Zulu 7's are too old).
# - Every run: install Maven 3.8.8, since the image's Maven 3.9.x needs Java 8+.

if [ "${SEAL_JDK:-}" = "7" ]; then
  BASE_CACERTS=$(find -L "$JAVA_HOME" -name cacerts | head -n1)
  mkdir -p /tmp/zulu-jdk
  curl -fsSL --retry 5 -o /tmp/zulu7.tar.gz \
    https://cdn.azul.com/zulu/bin/zulu7.56.0.11-ca-jdk7.0.352-linux_x64.tar.gz
  tar -xzf /tmp/zulu7.tar.gz -C /tmp/zulu-jdk --strip-components=1
  if [ -n "$BASE_CACERTS" ]; then
    cp "$BASE_CACERTS" /tmp/zulu-jdk/jre/lib/security/cacerts
  fi
  export JAVA_HOME=/tmp/zulu-jdk
  export PATH="$JAVA_HOME/bin:$PATH"
  export MAVEN_OPTS="-Dhttps.protocols=TLSv1.2 -XX:MaxPermSize=512m"
fi

SEAL_MVN_VERSION=3.8.8
mkdir -p /tmp/seal-maven
curl -fsSL --retry 5 -o /tmp/seal-maven.tar.gz \
  "https://dlcdn.apache.org/maven/maven-3/${SEAL_MVN_VERSION}/binaries/apache-maven-${SEAL_MVN_VERSION}-bin.tar.gz" \
  || curl -fsSL --retry 5 -o /tmp/seal-maven.tar.gz \
  "https://archive.apache.org/dist/maven/maven-3/${SEAL_MVN_VERSION}/binaries/apache-maven-${SEAL_MVN_VERSION}-bin.tar.gz"
tar -xzf /tmp/seal-maven.tar.gz -C /tmp/seal-maven --strip-components=1
export M2_HOME=/tmp/seal-maven
export MAVEN_HOME=/tmp/seal-maven
export PATH="/tmp/seal-maven/bin:$PATH"
java -version
mvn -v
