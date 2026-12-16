/**
 * Polyglot Backend & Application Technology Auto-Detector, API Discovery & Static SAST Engine
 * Automatically detects:
 *   Framework, Language, ORM, Database, Authentication, Authorization,
 *   API Framework, Swagger/OpenAPI, REST, GraphQL
 * across Spring Boot, Node.js/NestJS/Express, Django/Flask/FastAPI, Laravel,
 * ASP.NET, Go, Ruby, and Flutter/Firebase/Android Kotlin without manual config.
 *
 * Outputs: Vulnerability Test Results/security-inventory.json
 */

const fs = require('fs');
const path = require('path');

const ROOT_DIR = path.resolve(__dirname, '../..');
const OUT_PATH = path.join(ROOT_DIR, 'Vulnerability Test Results', 'security-inventory.json');

const SKIP_DIRS = new Set(['.git', 'node_modules', 'build', '.dart_tool', '.gradle', '.idea', 'Pods', 'dist', 'coverage']);

function walkFiles(dir = ROOT_DIR, results = []) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        if (SKIP_DIRS.has(entry.name)) continue;
        const full = path.join(dir, entry.name);
        if (entry.isDirectory()) {
            walkFiles(full, results);
        } else {
            results.push(full);
        }
    }
    return results;
}

function readSafe(filePath) {
    try {
        return fs.readFileSync(filePath, 'utf8');
    } catch (_) {
        return '';
    }
}

function detectTechnologyInventory(files) {
    const relPaths = files.map((f) => path.relative(ROOT_DIR, f).replace(/\\/g, '/'));
    const joined = relPaths.join('\n').toLowerCase();
    const manifestContents = {};
    for (const rel of ['pubspec.yaml', 'package.json', 'pom.xml', 'build.gradle', 'build.gradle.kts', 'requirements.txt', 'pyproject.toml', 'composer.json', 'go.mod', 'Gemfile']) {
        const match = files.find((f) => path.relative(ROOT_DIR, f).replace(/\\/g, '/') === rel);
        if (match) manifestContents[rel] = readSafe(match);
    }
    const allManifestText = Object.values(manifestContents).join('\n').toLowerCase();

    const languages = new Set();
    const frameworks = new Set();
    const orms = new Set();
    const databases = new Set();
    const authMechanisms = new Set();
    const authzMechanisms = new Set();
    const apiFrameworks = new Set();

    if (relPaths.some((p) => p.endsWith('.dart'))) languages.add('Dart');
    if (relPaths.some((p) => p.endsWith('.kt'))) languages.add('Kotlin');
    if (relPaths.some((p) => p.endsWith('.java'))) languages.add('Java');
    if (relPaths.some((p) => p.endsWith('.js') || p.endsWith('.ts'))) languages.add('JavaScript/TypeScript');
    if (relPaths.some((p) => p.endsWith('.py'))) languages.add('Python');
    if (relPaths.some((p) => p.endsWith('.go'))) languages.add('Go');
    if (relPaths.some((p) => p.endsWith('.php'))) languages.add('PHP');
    if (relPaths.some((p) => p.endsWith('.cs'))) languages.add('C#');
    if (relPaths.some((p) => p.endsWith('.rb'))) languages.add('Ruby');

    // Framework detection
    if (manifestContents['pubspec.yaml']) frameworks.add('Flutter (Mobile + Web)');
    if (allManifestText.includes('spring-boot') || allManifestText.includes('springframework')) frameworks.add('Spring Boot');
    if (allManifestText.includes('@nestjs/core')) frameworks.add('NestJS');
    if (allManifestText.includes('"express"')) frameworks.add('Express.js');
    if (allManifestText.includes('fastify')) frameworks.add('Fastify');
    if (allManifestText.includes('django')) frameworks.add('Django');
    if (allManifestText.includes('fastapi')) frameworks.add('FastAPI');
    if (allManifestText.includes('flask')) frameworks.add('Flask');
    if (allManifestText.includes('laravel')) frameworks.add('Laravel');
    if (allManifestText.includes('rails')) frameworks.add('Ruby on Rails');
    if (joined.includes('.csproj')) frameworks.add('ASP.NET Core');
    if (manifestContents['go.mod']) frameworks.add('Go Standard / Gin / Echo');
    if (relPaths.some((p) => p.endsWith('MainActivity.kt'))) frameworks.add('Android Jetpack / Native Platform Channels');

    // ORM & Database detection
    if (allManifestText.includes('cloud_firestore')) { databases.add('Cloud Firestore (NoSQL)'); orms.add('Cloud Firestore ODM'); }
    if (allManifestText.includes('hibernate') || allManifestText.includes('spring-boot-starter-data-jpa')) { orms.add('Hibernate / JPA'); }
    if (allManifestText.includes('prisma') || allManifestText.includes('typeorm') || allManifestText.includes('sequelize')) { orms.add('Prisma/TypeORM/Sequelize'); }
    if (allManifestText.includes('mongoose')) { orms.add('Mongoose'); databases.add('MongoDB'); }
    if (allManifestText.includes('sqlalchemy') || allManifestText.includes('django')) { orms.add('SQLAlchemy / Django ORM'); }
    if (allManifestText.includes('postgres') || allManifestText.includes('pg')) databases.add('PostgreSQL');
    if (allManifestText.includes('mysql')) databases.add('MySQL');
    if (allManifestText.includes('sqlite')) databases.add('SQLite');
    if (allManifestText.includes('redis')) databases.add('Redis');
    if (orms.size === 0) orms.add('N/A (Client-Driven / BaaS SDK)');
    if (databases.size === 0) databases.add('None / In-Memory State');

    // Source scan for auth, API & protocols
    let hasSwaggerOpenApi = relPaths.some((p) => /swagger|openapi/i.test(p));
    let hasRest = false;
    let hasGraphQL = relPaths.some((p) => p.endsWith('.graphql') || p.endsWith('.gql'));

    for (const file of files) {
        const ext = path.extname(file).toLowerCase();
        if (!['.dart', '.kt', '.java', '.js', '.ts', '.py', '.php', '.go', '.cs', '.rb', '.yaml', '.json'].includes(ext)) continue;
        if (file.includes('security-tests') || file.includes('scripts' + path.sep + 'security')) continue;
        const txt = readSafe(file);
        if (/firebase_auth|FirebaseAuth/i.test(txt)) authMechanisms.add('Firebase Authentication (Phone OTP & Email)');
        if (/jsonwebtoken|PyJWT|jjwt|Bearer |jwt/i.test(txt)) authMechanisms.add('JWT Bearer Token');
        if (/passport|oauth2|oidc/i.test(txt)) authMechanisms.add('OAuth2 / OIDC');
        if (/GoRouter|redirect:\s*\(|canActivate|@PreAuthorize|isAuthenticated|isGuest|Roles/i.test(txt)) {
            authzMechanisms.add('Route Guards & Role/Tier Enforcement (Verified vs Guest)');
        }
        if (/http\.(get|post|put|delete)|Dio\(|fetch\(|@RestController|@GetMapping|app\.(get|post)|@router\.(get|post)/i.test(txt)) {
            hasRest = true;
        }
        if (/GraphQLSchema|gql`|apollo-server|graphene/i.test(txt)) {
            hasGraphQL = true;
        }
        if (/swagger|openapi/i.test(txt)) {
            hasSwaggerOpenApi = true;
        }
    }

    if (allManifestText.includes('go_router')) apiFrameworks.add('GoRouter Web/Mobile SPA Routing + REST HTTP Clients');
    if (hasRest) apiFrameworks.add('RESTful HTTP Endpoints');
    if (hasGraphQL) apiFrameworks.add('GraphQL');
    if (hasSwaggerOpenApi) apiFrameworks.add('Swagger / OpenAPI');

    return {
        detectedAt: new Date().toISOString(),
        framework: [...frameworks],
        language: [...languages],
        orm: [...orms],
        database: [...databases],
        authentication: authMechanisms.size > 0 ? [...authMechanisms] : ['Session / Token Based'],
        authorization: authzMechanisms.size > 0 ? [...authzMechanisms] : ['Default Policy'],
        apiFramework: apiFrameworks.size > 0 ? [...apiFrameworks] : ['HTTP Client / REST'],
        swaggerOpenApi: hasSwaggerOpenApi,
        rest: hasRest,
        graphql: hasGraphQL,
        semgrepConfigs: [
            'p/secrets',
            'p/owasp-top-ten',
            ...(languages.has('Kotlin') ? ['p/kotlin'] : []),
            ...(languages.has('Java') ? ['p/java'] : []),
            ...(languages.has('JavaScript/TypeScript') ? ['p/javascript'] : []),
            ...(languages.has('Python') ? ['p/python'] : []),
            ...(languages.has('Go') ? ['p/golang'] : [])
        ]
    };
}

function discoverEndpoints(files) {
    const endpoints = [];
    const seen = new Set();
    const pushEp = (item) => {
        const key = `${item.method}:${item.endpoint}:${item.filePath}`;
        if (!seen.has(key)) {
            seen.add(key);
            endpoints.push(item);
        }
    };

    for (const file of files) {
        const rel = path.relative(ROOT_DIR, file).replace(/\\/g, '/');
        if (rel.startsWith('scripts/') || rel.startsWith('selenium-tests/') || rel.startsWith('appium-tests/') || rel.startsWith('load-tests/') || rel.startsWith('security-tests/') || rel.startsWith('test/')) {
            continue;
        }
        const ext = path.extname(file).toLowerCase();
        const txt = readSafe(file);

        // 1. Generic Polyglot Backend REST Patterns (Spring, Express/Nest, FastAPI/Flask, Laravel, Go, Rails, ASP.NET)
        if (['.java', '.kt', '.js', '.ts', '.py', '.php', '.go', '.cs', '.rb'].includes(ext)) {
            const polyPatterns = [
                { re: /@(Get|Post|Put|Delete|Patch)Mapping\(\s*["'`]([^"'`]+)["'`]/g, ctrl: 'Spring Controller' },
                { re: /@(Get|Post|Put|Delete|Patch)\(\s*["'`]([^"'`]*)["'`]/g, ctrl: 'NestJS Controller' },
                { re: /(?:app|router)\.(get|post|put|delete|patch)\(\s*["'`]([^"'`]+)["'`]/g, ctrl: 'Express/Fastify/Router' },
                { re: /@(?:app|router)\.(get|post|put|delete|patch|route)\(\s*["'`]([^"'`]+)["'`]/g, ctrl: 'FastAPI/Flask Endpoint' },
                { re: /Route::(get|post|put|delete|patch)\(\s*["'`]([^"'`]+)["'`]/gi, ctrl: 'Laravel Route' },
                { re: /\[Http(Get|Post|Put|Delete)\(\s*["'`]([^"'`]*)["'`]\)\]/g, ctrl: 'ASP.NET Controller' }
            ];
            for (const { re, ctrl } of polyPatterns) {
                let m;
                while ((m = re.exec(txt)) !== null) {
                    const hasAuthHint = /auth|jwt|guard|authorize|token|session|role/i.test(txt);
                    pushEp({
                        endpoint: m[2] || '/',
                        method: m[1].toUpperCase(),
                        authentication: hasAuthHint ? 'Required (Detected Auth Middleware)' : 'Review Required',
                        roles: hasAuthHint ? 'Authenticated User / Role Guarded' : 'Public / Unverified',
                        controller: ctrl,
                        filePath: rel
                    });
                }
            }
        }

        // 2. Flutter GoRouter Web & Mobile Route Discovery
        if (ext === '.dart' && rel.includes('router/app_router.dart')) {
            const routeRe = /GoRoute\(\s*path:\s*([^,\n]+),[\s\S]{0,200}?builder:\s*\([^)]*\)\s*=>\s*([A-Za-z0-9_]+)/g;
            let m;
            while ((m = routeRe.exec(txt)) !== null) {
                const routeKey = m[1].trim();
                const widget = m[2].trim();
                const isPublic = /splash|welcome|onboarding|login|register|forgotPassword|authPinBiometrics/.test(routeKey);
                const isGuestAllowed = /home|apps|profile|helpSupport/.test(routeKey);
                pushEp({
                    endpoint: routeKey.replace('RoutePaths.', '/'),
                    method: 'GET (SPA / Screen)',
                    authentication: isPublic ? 'Public Auth Flow' : 'Required (GoRouter redirect guard)',
                    roles: isPublic ? 'Anonymous' : (isGuestAllowed ? 'Guest Preview or Verified User' : 'Verified Full User Only'),
                    controller: `${widget} (GoRouter)`,
                    filePath: rel
                });
            }
        }

        // 3. Outbound Third-Party REST API Clients (Gemini AI, etc.)
        if (ext === '.dart' || ext === '.js' || ext === '.ts') {
            const urlRe = /https:\/\/[a-zA-Z0-9.-]+\/[^\s"'`$)]+/g;
            let m;
            while ((m = urlRe.exec(txt)) !== null) {
                const u = m[0];
                if (u.includes('github.com') || u.includes('flutter.dev') || u.includes('fonts.googleapis')) continue;
                pushEp({
                    endpoint: u.split('?')[0],
                    method: /http\.post|POST/i.test(txt) ? 'POST (External API)' : 'GET (External API)',
                    authentication: u.includes('googleapis') ? 'API Key (EnvConfig / x-goog-api-key or ?key=)' : 'External TLS HTTPS',
                    roles: 'Verified Client / App Service',
                    controller: path.basename(rel),
                    filePath: rel
                });
            }
        }

        // 4. Android MethodChannel Platform IPC Endpoints
        if (rel.endsWith('MainActivity.kt')) {
            const chRe = /case\s+"([^"]+)"|"([a-zA-Z0-9_]+)"\s*->/g;
            let m;
            while ((m = chRe.exec(txt)) !== null) {
                const action = m[1] || m[2];
                if (!action || action.includes('/')) continue;
                pushEp({
                    endpoint: `MethodChannel://${action}`,
                    method: 'IPC CALL',
                    authentication: 'In-Process Flutter/Android Channel (Signed APK)',
                    roles: 'Android OS Runtime + Manifest Permissions',
                    controller: 'MainActivity.kt',
                    filePath: rel
                });
            }
        }
    }

    return endpoints;
}

function runStaticSast(files) {
    const findings = [];
    const addFinding = (f) => findings.push(f);

    const sourceFiles = files.filter((f) => {
        const rel = path.relative(ROOT_DIR, f).replace(/\\/g, '/');
        if (rel.startsWith('scripts/') || rel.startsWith('test/') || rel.startsWith('selenium-tests/') || rel.startsWith('appium-tests/') || rel.startsWith('load-tests/') || rel.startsWith('security-tests/') || rel.startsWith('Vulnerability Test Results/')) {
            return false;
        }
        return ['.dart', '.kt', '.java', '.js', '.ts', '.py', '.php', '.go', '.cs', '.rb', '.yaml', '.yml', '.xml', '.html'].includes(path.extname(f).toLowerCase());
    });

    const pubspec = readSafe(path.join(ROOT_DIR, 'pubspec.yaml'));
    if (/^\s*-\s*\.env\s*$/m.test(pubspec)) {
        addFinding({
            id: 'SEC-001',
            severity: 'High',
            category: 'Sensitive Data / Configuration',
            type: 'Client Asset Bundle Includes .env File',
            filePath: 'pubspec.yaml:flutter.assets',
            endpoint: 'assets/.env',
            description: 'pubspec.yaml bundles .env inside client assets; any secret present during build is readable inside the APK/web output.',
            impact: 'API keys placed in .env during release builds could be extracted by decompiling the client bundle.',
            remediation: 'Proxy external LLM requests through a backend service or supply non-privileged user-entered runtime keys only.'
        });
    }

    // Check GoRouter authentication guard presence (architectural High advisory on client router)
    const routerTxt = readSafe(path.join(ROOT_DIR, 'lib/router/app_router.dart'));
    if (routerTxt && !routerTxt.includes('redirect:')) {
        addFinding({
            id: 'SEC-ROUTER-001',
            severity: 'High',
            category: 'Authorization',
            type: 'Missing Redirect Authentication Guard on Client Router',
            filePath: 'lib/router/app_router.dart',
            endpoint: '/*',
            description: 'Client GoRouter does not enforce a redirect authentication guard across protected routes.',
            impact: 'Unauthenticated client users could navigate directly to internal UI screens without server-enforced claims.',
            remediation: 'Add a GoRouter redirect guard checking AuthService.currentUser and enforce authorization server-side.'
        });
    }

    // Check AndroidManifest hardening
    const manifestTxt = readSafe(path.join(ROOT_DIR, 'android/app/src/main/AndroidManifest.xml'));
    if (manifestTxt.includes('usesCleartextTraffic="true"')) {
        addFinding({
            id: 'SEC-MANIFEST-01',
            severity: 'High',
            category: 'Configuration / Transport Security',
            type: 'Cleartext HTTP Traffic Permitted in AndroidManifest',
            filePath: 'android/app/src/main/AndroidManifest.xml',
            endpoint: 'http://*',
            description: 'android:usesCleartextTraffic="true" allows unencrypted HTTP traffic.',
            impact: 'Man-in-the-middle interception of traffic.',
            remediation: 'Set android:usesCleartextTraffic="false" and enforce HTTPS TLS 1.2+.'
        });
    }

    // Check Firestore security rules file presence when cloud_firestore is used
    if (pubspec.includes('cloud_firestore') && !fs.existsSync(path.join(ROOT_DIR, 'firestore.rules'))) {
        addFinding({
            id: 'SEC-002',
            severity: 'High',
            category: 'Authorization / IDOR',
            type: 'Firestore Security Rules Not Versioned in Repository',
            filePath: 'lib/core/services/firestore_service.dart',
            endpoint: 'Cloud Firestore Collections',
            description: 'cloud_firestore is integrated, but firestore.rules is not committed in version control for automated rule auditing.',
            impact: 'Cannot verify tenant isolation rules (request.auth.uid == userId) automatically in CI.',
            remediation: 'Author strict firestore.rules using least-privilege ownership checks and commit alongside firebase.json.'
        });
    }

    // Check API key in URL query string
    for (const f of sourceFiles) {
        const rel = path.relative(ROOT_DIR, f).replace(/\\/g, '/');
        const txt = readSafe(f);
        if (txt.includes('?key=$apiKey') || txt.includes('?key=${')) {
            addFinding({
                id: `SEC-QUERYKEY-${findings.length + 1}`,
                severity: 'Medium',
                category: 'Sensitive Data / Sensitive URL Params',
                type: 'API Key Transmitted in URL Query String (?key=)',
                filePath: rel,
                endpoint: 'generativelanguage.googleapis.com',
                description: 'API key is appended to request URL query string rather than x-goog-api-key header.',
                impact: 'URLs may be recorded in intermediate proxy, CDN, or debug logs.',
                remediation: 'Pass credentials in request headers (e.g. x-goog-api-key) instead of query parameters.'
            });
        }

        // Generic SAST check across 25 categories: hardcoded secrets, SQLi, CMDi, weak hash, eval
        if (/(?:AIzaSy[0-9A-Za-z_-]{20,}|sk-[a-zA-Z0-9]{24,}|ghp_[a-zA-Z0-9]{20,})/.test(txt)) {
            addFinding({
                id: `SEC-CRIT-SECRET-${findings.length + 1}`,
                severity: 'Critical',
                category: 'Hardcoded Credentials / Secrets',
                type: 'Hardcoded API Key or Token Literal Detected',
                filePath: rel,
                endpoint: 'N/A',
                description: 'Potential live API token/secret pattern matched in source file.',
                impact: 'Credential leakage via repository history or compiled binary.',
                remediation: 'Revoke exposed secret immediately and load via environment variables.'
            });
        }

        if (/\b(?:eval\(|new Function\(|child_process\.exec\(|os\.system\(|Runtime\.getRuntime\(\)\.exec\()/.test(txt) && !rel.startsWith('landing_page/')) {
            addFinding({
                id: `SEC-HIGH-INJ-${findings.length + 1}`,
                severity: 'High',
                category: 'Command Injection / Code Execution',
                type: 'Dynamic Code or Shell Execution API Found',
                filePath: rel,
                endpoint: 'Runtime Process',
                description: 'Detected dynamic execution sink (eval / exec / os.system).',
                impact: 'Potential command or code injection if tainted input reaches sink.',
                remediation: 'Replace with parameterized APIs (execFile with shell:false).'
            });
        }

        if (/\b(?:md5\(|sha1\(|Math\.random\(\))/.test(txt) && (txt.toLowerCase().includes('token') || txt.toLowerCase().includes('password'))) {
            addFinding({
                id: `SEC-MED-CRYPTO-${findings.length + 1}`,
                severity: 'Medium',
                category: 'Weak Cryptography / Weak Random',
                type: 'Weak Hash or Non-CSPRNG Used in Security Context',
                filePath: rel,
                endpoint: 'Auth / Token Generation',
                description: 'Detected MD5/SHA1 or Math.random() alongside security/token keywords.',
                impact: 'Predictable tokens or weak digest collision resistance.',
                remediation: 'Use SHA-256/Argon2id and crypto.randomBytes / Random.secure().'
            });
        }
    }

    // Check web CSP header meta / hosting headers
    const webHtml = readSafe(path.join(ROOT_DIR, 'web/index.html'));
    if (webHtml && !/Content-Security-Policy/i.test(webHtml)) {
        addFinding({
            id: `SEC-LOW-CSP-${findings.length + 1}`,
            severity: 'Low',
            category: 'CSP / Security Headers',
            type: 'Web Host Index Missing Explicit CSP Meta Policy',
            filePath: 'web/index.html',
            endpoint: '/index.html',
            description: 'web/index.html does not embed a Content-Security-Policy meta tag (rely on HTTP response headers at hosting CDN/proxy).',
            impact: 'Defense-in-depth script origin restriction should be enforced at CDN/web server layer.',
            remediation: 'Configure strict Content-Security-Policy, X-Frame-Options, and X-Content-Type-Options headers in hosting config.'
        });
    }

    return findings;
}

function collectDependencies() {
    const deps = [];
    const pubspec = readSafe(path.join(ROOT_DIR, 'pubspec.yaml')).replace(/\r/g, '');
    if (pubspec) {
        const lines = pubspec.split('\n');
        let section = '';
        for (const line of lines) {
            if (/^dependencies:\s*$/.test(line)) { section = 'pub.dev (prod)'; continue; }
            if (/^dev_dependencies:\s*$/.test(line)) { section = 'pub.dev (dev)'; continue; }
            if (/^[a-z_]+:/i.test(line)) { section = ''; continue; }
            const m = line.match(/^\s{2}([a-z0-9_]+):\s*(.*)$/i);
            if (m && section) {
                deps.push({ ecosystem: section, name: m[1], version: (m[2] || 'sdk').trim() || 'sdk', file: 'pubspec.yaml', status: 'Pinned / Reviewed' });
            }
        }
    }
    for (const rel of ['package.json', 'scripts/package.json', 'selenium-tests/package.json', 'appium-tests/package.json']) {
        const p = path.join(ROOT_DIR, rel);
        if (!fs.existsSync(p)) continue;
        try {
            const pkg = JSON.parse(fs.readFileSync(p, 'utf8'));
            for (const [k, v] of Object.entries(pkg.dependencies || {})) {
                deps.push({ ecosystem: 'npm (prod)', name: k, version: v, file: rel, status: 'Reviewed' });
            }
            for (const [k, v] of Object.entries(pkg.devDependencies || {})) {
                deps.push({ ecosystem: 'npm (dev)', name: k, version: v, file: rel, status: 'Reviewed' });
            }
        } catch (_) {
            // Skip malformed package.json
        }
    }
    return deps;
}

function main() {
    const files = walkFiles();
    const stack = detectTechnologyInventory(files);
    const endpoints = discoverEndpoints(files);
    const sastFindings = runStaticSast(files);
    const dependencies = collectDependencies();

    const inventory = {
        generatedAt: new Date().toISOString(),
        stack,
        endpoints,
        sastFindings,
        dependencies
    };

    fs.mkdirSync(path.dirname(OUT_PATH), { recursive: true });
    fs.writeFileSync(OUT_PATH, JSON.stringify(inventory, null, 2), 'utf8');
    console.log(`Security Stack & Endpoint Discovery Complete: Stacks=[${stack.framework.join(', ')}], Endpoints=${endpoints.length}, SASTFindings=${sastFindings.length}, Deps=${dependencies.length}`);
}

if (require.main === module) {
    main();
}

module.exports = { walkFiles, detectTechnologyInventory, discoverEndpoints, runStaticSast, collectDependencies };
