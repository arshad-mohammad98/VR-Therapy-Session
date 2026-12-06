package com.vrtherapy;

import com.vrtherapy.util.NetworkUtil;
import org.apache.catalina.WebResourceRoot;
import org.apache.catalina.connector.Connector;
import org.apache.catalina.core.StandardContext;
import org.apache.catalina.startup.Tomcat;
import org.apache.catalina.webresources.DirResourceSet;
import org.apache.catalina.webresources.StandardRoot;
import org.apache.coyote.http11.Http11NioProtocol;
import org.apache.tomcat.util.net.SSLHostConfig;
import org.apache.tomcat.util.net.SSLHostConfigCertificate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

/**
 * Embedded Apache Tomcat 10.1 launcher for the
 * "Virtual Reality Therapy Sessions: Connected VR Mental Health Platform".
 *
 * <p>Supports HTTP (default port 8080) and optional TLS/HTTPS (default port 8443)
 * loaded from {@code app.properties} for mobile/Meta Quest WebXR sensor access.</p>
 *
 * <pre>
 *   .\mvnw.cmd compile exec:java
 * </pre>
 */
public class MainServer {

    private static final Logger logger = LoggerFactory.getLogger(MainServer.class);
    private static final int DEFAULT_HTTP_PORT = 8080;
    private static final int DEFAULT_HTTPS_PORT = 8443;

    /**
     * Boots the embedded Tomcat container, mounts {@code src/main/webapp}, and awaits requests.
     *
     * @param args optional CLI arguments
     * @throws Exception if Tomcat fails to start
     */
    public static void main(String[] args) throws Exception {
        Properties appProps = loadAppProperties();
        int httpPort = resolvePort(System.getProperty("server.port"), System.getenv("PORT"),
                appProps.getProperty("server.http.port"), DEFAULT_HTTP_PORT);
        int httpsPort = resolvePort(System.getProperty("server.https.port"), System.getenv("HTTPS_PORT"),
                appProps.getProperty("server.https.port"), DEFAULT_HTTPS_PORT);

        Tomcat tomcat = new Tomcat();
        tomcat.setPort(httpPort);
        tomcat.setBaseDir("target/tomcat");
        tomcat.getConnector();

        // Initialize HTTPS connector when PKCS12 keystore and configured password exist
        String keystoreName = appProps.getProperty("server.keystore.file", "vrtherapy.p12").trim();
        String keystorePassword = resolveKeystorePassword(appProps);
        String keystoreAlias = appProps.getProperty("server.keystore.alias", "vrtherapy").trim();
        String keystoreType = appProps.getProperty("server.keystore.type", "PKCS12").trim();
        File keystoreFile = findKeystoreFile(keystoreName);
        boolean httpsEnabled = false;

        if (Boolean.parseBoolean(appProps.getProperty("server.https.enabled", "true"))
                && keystoreFile != null && keystoreFile.exists()
                && keystorePassword != null && !keystorePassword.isBlank()) {
            try {
                Connector httpsConnector = new Connector("org.apache.coyote.http11.Http11NioProtocol");
                httpsConnector.setPort(httpsPort);
                httpsConnector.setSecure(true);
                httpsConnector.setScheme("https");

                Http11NioProtocol protocol = (Http11NioProtocol) httpsConnector.getProtocolHandler();
                protocol.setSSLEnabled(true);

                SSLHostConfig sslHostConfig = new SSLHostConfig();
                sslHostConfig.setHostName("_default_");
                SSLHostConfigCertificate cert = new SSLHostConfigCertificate(
                        sslHostConfig, SSLHostConfigCertificate.Type.RSA);
                cert.setCertificateKeystoreFile(keystoreFile.getAbsolutePath());
                cert.setCertificateKeystorePassword(keystorePassword);
                cert.setCertificateKeystoreType(keystoreType);
                cert.setCertificateKeyAlias(keystoreAlias);

                sslHostConfig.addCertificate(cert);
                httpsConnector.addSslHostConfig(sslHostConfig);

                tomcat.getService().addConnector(httpsConnector);
                httpsEnabled = true;
            } catch (Exception ex) {
                logger.warn("Failed to initialize HTTPS connector on port {}: {}", httpsPort, ex.getMessage());
            }
        }
        System.setProperty("vr.embedded.https.active", String.valueOf(httpsEnabled));

        File webappDir = new File("src/main/webapp");
        if (!webappDir.exists()) {
            webappDir = new File("webapp");
        }
        if (!webappDir.exists()) {
            webappDir = new File(".");
        }

        StandardContext ctx = (StandardContext) tomcat.addWebapp("", webappDir.getAbsolutePath());
        ctx.setParentClassLoader(MainServer.class.getClassLoader());
        ctx.setReloadable(false);

        File additionWebInfClasses = new File("target/classes");
        if (additionWebInfClasses.exists()) {
            WebResourceRoot resources = new StandardRoot(ctx);
            resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/classes",
                    additionWebInfClasses.getAbsolutePath(), "/"));
            ctx.setResources(resources);
        }

        String lanIp = NetworkUtil.getPrimaryLanIp();
        logger.info("===============================================================================");
        logger.info("   VIRTUAL REALITY THERAPY SESSIONS: CONNECTED VR MENTAL HEALTH PLATFORM       ");
        logger.info("   Jakarta Servlet 6.0 | JSP 3.1 | JSTL 3.0 | Raw JDBC Architecture             ");
        logger.info("===============================================================================");
        logger.info("   -> Local HTTP:          http://localhost:{}/", httpPort);
        if (httpsEnabled) {
            logger.info("   -> Local HTTPS (Secure): https://localhost:{}/", httpsPort);
            logger.info("   -> Phone/Quest HTTPS:   https://{}:{}/", lanIp, httpsPort);
            logger.info("   -> WebXR Launch (VR):   https://{}:{}/vr/launch", lanIp, httpsPort);
        } else {
            logger.info("   -> Phone/Quest HTTP:    http://{}:{}/", lanIp, httpPort);
            logger.info("   [NOTICE] Run scripts/generate-cert.bat to enable HTTPS on port {} for WebXR sensors.", httpsPort);
        }
        logger.info("   -> Device Simulator:    http://localhost:{}/simulator", httpPort);
        logger.info("   -> Default Logins:      therapist1 / therapist123 | patient1 / patient123 | admin / admin123");
        logger.info("===============================================================================");

        tomcat.start();
        tomcat.getServer().await();
    }

    private static Properties loadAppProperties() {
        Properties props = new Properties();
        try (InputStream in = MainServer.class.getClassLoader().getResourceAsStream("app.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException ex) {
            logger.warn("Unable to read app.properties: {}", ex.getMessage());
        }
        return props;
    }

    private static String resolveKeystorePassword(Properties appProps) {
        String propPass = System.getProperty("vr.keystore.password");
        if (propPass != null && !propPass.isBlank()) {
            return propPass;
        }
        String envPass = System.getenv("VR_KEYSTORE_PASSWORD");
        if (envPass != null && !envPass.isBlank()) {
            return envPass;
        }
        String cfgPass = appProps.getProperty("server.keystore.password");
        if (cfgPass == null || cfgPass.isBlank() || "your_keystore_password".equalsIgnoreCase(cfgPass.trim())) {
            return null;
        }
        return cfgPass.trim();
    }

    private static int resolvePort(String sysProp, String envVal, String configVal, int fallback) {
        for (String candidate : new String[]{sysProp, envVal, configVal}) {
            if (candidate != null && !candidate.isBlank()) {
                try {
                    return Integer.parseInt(candidate.trim());
                } catch (NumberFormatException ignored) {
                    // Try next candidate
                }
            }
        }
        return fallback;
    }

    private static File findKeystoreFile(String keystoreName) {
        File[] candidates = new File[]{
                new File("src/main/resources/" + keystoreName),
                new File(keystoreName),
                new File("target/classes/" + keystoreName)
        };
        for (File candidate : candidates) {
            if (candidate.exists()) {
                return candidate;
            }
        }
        return null;
    }
}
