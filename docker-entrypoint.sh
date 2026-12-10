#!/bin/sh
set -e

PORT_VALUE="${PORT:-8080}"
sed -i "s/<Connector port=\"[0-9]*\" protocol=\"HTTP\/1.1\"/<Connector port=\"${PORT_VALUE}\" protocol=\"HTTP\/1.1\"/" /usr/local/tomcat/conf/server.xml

if [ -n "$DB_URL" ]; then
    mkdir -p /usr/local/tomcat/conf/Catalina/localhost
    ESC_URL=$(printf '%s' "$DB_URL" | sed 's/&amp;/\&/g; s/&/\&amp;/g')
    cat > /usr/local/tomcat/conf/Catalina/localhost/ROOT.xml <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<Context>
    <Resource name="jdbc/murach" auth="Container"
              driverClassName="org.postgresql.Driver"
              url="${ESC_URL}"
              username="${DB_USER}" password="${DB_PASSWORD}"
              maxTotal="100" maxIdle="30" maxWaitMillis="10000"
              logAbandoned="true" removeAbandonedOnBorrow="true"
              removeAbandonedTimeout="60" type="javax.sql.DataSource" />
</Context>
EOF
fi

exec catalina.sh run
