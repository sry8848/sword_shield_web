$ErrorActionPreference = 'Stop'

$backendDir = Split-Path -Parent $PSScriptRoot
$localDir = Join-Path $backendDir '.local'
$keyPath = Join-Path $localDir 'identity-dev.pem'
$envExamplePath = Join-Path $backendDir '.env.example'
$envPath = Join-Path $backendDir '.env'

New-Item -ItemType Directory -Path $localDir -Force | Out-Null

if (-not (Test-Path -LiteralPath $keyPath)) {
    Write-Host '正在生成本地开发用 RSA 2048 签名私钥...' -ForegroundColor Cyan
    $rsa = [System.Security.Cryptography.RSA]::Create(2048)
    try {
        if ($rsa | Get-Member -Name 'ExportPkcs8PrivateKeyPem' -MemberType Method) {
            $pem = $rsa.ExportPkcs8PrivateKeyPem()
            [System.IO.File]::WriteAllText($keyPath, $pem, [System.Text.Encoding]::ASCII)
        } else {
            # 兼容 Windows PowerShell 5.1：调用本机 JDK 生成标准 PKCS#8 PEM
            $tempJava = Join-Path ([System.IO.Path]::GetTempPath()) ("GenDevKey_" + [guid]::NewGuid().ToString('N') + ".java")
            $javaCode = @'
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyPairGenerator;
import java.util.Base64;

public class GenDevKey {
    public static void main(String[] args) throws Exception {
        var gen = KeyPairGenerator.getInstance("RSA");
        gen.initialize(2048);
        byte[] encoded = gen.generateKeyPair().getPrivate().getEncoded();
        String body = Base64.getMimeEncoder(64, "\n".getBytes(StandardCharsets.US_ASCII)).encodeToString(encoded);
        String pem = "-----BEGIN PRIVATE KEY-----\n" + body + "\n-----END PRIVATE KEY-----\n";
        Files.writeString(Path.of(args[0]), pem, StandardCharsets.US_ASCII);
    }
}
'@
            try {
                [System.IO.File]::WriteAllText($tempJava, $javaCode, [System.Text.Encoding]::ASCII)
                & java $tempJava $keyPath
                if ($LASTEXITCODE -ne 0) {
                    throw "调用 java 生成私钥失败（退出码 $LASTEXITCODE），请确认 java (JDK 17+) 已在 PATH 中。"
                }
            } finally {
                Remove-Item -LiteralPath $tempJava -Force -ErrorAction SilentlyContinue
            }
        }
    } finally {
        $rsa.Dispose()
    }
    Write-Host "已生成开发私钥: $keyPath" -ForegroundColor Green
} else {
    Write-Host "复用已有开发私钥: $keyPath" -ForegroundColor DarkGray
}

$keyUri = ([uri]$keyPath).AbsoluteUri

if (-not (Test-Path -LiteralPath $envPath)) {
    $content = Get-Content -LiteralPath $envExamplePath -Raw -Encoding UTF8
    $content = $content -replace '#\s*IDENTITY_PORTAL_PRIVATE_KEY=.*', "IDENTITY_PORTAL_PRIVATE_KEY=$keyUri"
    [System.IO.File]::WriteAllText($envPath, $content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "已生成本地配置文件: $envPath" -ForegroundColor Green
    Write-Host '请打开 backend\.env 填入 IDENTITY_DEV_DB_PASSWORD 和 SPRING_DATA_REDIS_PASSWORD。' -ForegroundColor Yellow
} else {
    $existing = Get-Content -LiteralPath $envPath -Raw -Encoding UTF8
    if ($existing -notmatch '(?m)^\s*IDENTITY_PORTAL_PRIVATE_KEY=') {
        if ($existing -match '(?m)^#\s*IDENTITY_PORTAL_PRIVATE_KEY=.*') {
            $updated = $existing -replace '(?m)^#\s*IDENTITY_PORTAL_PRIVATE_KEY=.*', "IDENTITY_PORTAL_PRIVATE_KEY=$keyUri"
        } else {
            $updated = $existing.TrimEnd() + "`r`nIDENTITY_PORTAL_PRIVATE_KEY=$keyUri`r`n"
        }
        [System.IO.File]::WriteAllText($envPath, $updated, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "已在现有 backend\.env 中补齐 IDENTITY_PORTAL_PRIVATE_KEY。" -ForegroundColor Green
    } else {
        Write-Host "已存在本地配置文件: $envPath（保留原有配置未覆盖）" -ForegroundColor DarkGray
    }
}
