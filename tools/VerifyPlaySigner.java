import java.io.InputStream;
import java.io.OutputStream;
import java.security.MessageDigest;
import java.util.HashSet;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Set;
import java.util.jar.JarFile;

class VerifyPlaySigner {
    public static void main(String[] args) throws Exception {
        String approved = System.getenv("K3_PLAY_UPLOAD_SHA256");
        if (approved == null || !approved.trim().matches(
                "(?i)([0-9a-f]{64}|[0-9a-f]{2}(:[0-9a-f]{2}){31})")) {
            throw new SecurityException("Missing or invalid Play upload certificate pin");
        }
        String expected = approved.trim().replace(":", "").toLowerCase(Locale.ROOT);
        MessageDigest sha256 = MessageDigest.getInstance("SHA-256");
        Set<String> names = new HashSet<>();
        int verified = 0;
        try (JarFile bundle = new JarFile(args[0], true)) {
            var entries = bundle.entries();
            while (entries.hasMoreElements()) {
                var entry = entries.nextElement();
                String name = entry.getName();
                if (!names.add(name)) {
                    throw new SecurityException("Duplicate AAB archive entry");
                }
                if (entry.isDirectory() || name.toUpperCase(Locale.ROOT).matches(
                        "META-INF/(MANIFEST\\.MF|[^/]+\\.(SF|RSA|DSA|EC))")) {
                    continue;
                }
                // Reading every byte triggers JAR digest and signature verification.
                try (InputStream payload = bundle.getInputStream(entry)) {
                    payload.transferTo(OutputStream.nullOutputStream());
                }
                var signers = entry.getCodeSigners();
                if (signers == null || signers.length != 1) {
                    throw new SecurityException("AAB payload must have exactly one verified signer");
                }
                var certificate = signers[0].getSignerCertPath().getCertificates().get(0);
                String actual = HexFormat.of().formatHex(sha256.digest(certificate.getEncoded()));
                if (!expected.equals(actual)) {
                    throw new SecurityException("AAB signer differs from Play-approved upload certificate");
                }
                verified++;
            }
        }
        if (verified == 0) {
            throw new SecurityException("No signed AAB payload found");
        }
    }
}
