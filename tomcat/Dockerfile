FROM tomcat:10.1-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY application.war /tmp/app.war
RUN mkdir /usr/local/tomcat/webapps/ROOT \
 && cd /usr/local/tomcat/webapps/ROOT \
 && jar xf /tmp/app.war \
 && rm /tmp/app.war
RUN sed -i 's#</Host>#  <Valve className="org.apache.catalina.valves.HealthCheckValve" path="/health" />\n      </Host>#' /usr/local/tomcat/conf/server.xml \
 && grep -n "HealthCheckValve" /usr/local/tomcat/conf/server.xml
EXPOSE 8080
