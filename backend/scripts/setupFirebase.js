/**
 * Provisions Firebase client apps + enables Email/Password auth
 * using the Admin service account.
 */
const fs = require('fs');
const path = require('path');
const { GoogleAuth } = require('google-auth-library');

const PROJECT_ID = 'ai-palmistry-e3779';
const PACKAGE_NAME = 'com.astraveda.astraveda';
const BUNDLE_ID = 'com.astraveda.astraveda';
const ROOT = path.resolve(__dirname, '../..');
const BACKEND = path.resolve(__dirname, '..');
const SA_PATH = path.join(BACKEND, 'serviceAccountKey.json');

async function getClient() {
  const auth = new GoogleAuth({
    keyFile: SA_PATH,
    scopes: [
      'https://www.googleapis.com/auth/cloud-platform',
      'https://www.googleapis.com/auth/firebase',
      'https://www.googleapis.com/auth/identitytoolkit',
    ],
  });
  return auth.getClient();
}

async function api(client, method, url, body) {
  const res = await client.request({
    method,
    url,
    data: body,
    validateStatus: () => true,
  });
  if (res.status >= 400) {
    const msg = typeof res.data === 'object' ? JSON.stringify(res.data) : res.data;
    throw new Error(`${method} ${url} -> ${res.status}: ${msg}`);
  }
  return res.data;
}

async function ensureAndroidApp(client) {
  const list = await api(
    client,
    'GET',
    `https://firebase.googleapis.com/v1beta1/projects/${PROJECT_ID}/androidApps`
  );
  const existing = (list.apps || []).find((a) => a.packageName === PACKAGE_NAME);
  if (existing) {
    console.log('Android app exists:', existing.appId);
    return existing;
  }
  console.log('Creating Android app...');
  const created = await api(
    client,
    'POST',
    `https://firebase.googleapis.com/v1beta1/projects/${PROJECT_ID}/androidApps`,
    { packageName: PACKAGE_NAME, displayName: 'AstraVeda Android' }
  );
  // Operation may be async
  if (created.name && created.name.includes('operations')) {
    let op = created;
    for (let i = 0; i < 20; i++) {
      await new Promise((r) => setTimeout(r, 1500));
      op = await api(client, 'GET', `https://firebase.googleapis.com/v1beta1/${created.name}`);
      if (op.done) break;
    }
    if (!op.response) throw new Error('Android app create did not finish');
    console.log('Android app created:', op.response.appId);
    return op.response;
  }
  console.log('Android app created:', created.appId);
  return created;
}

async function ensureWebApp(client) {
  const list = await api(
    client,
    'GET',
    `https://firebase.googleapis.com/v1beta1/projects/${PROJECT_ID}/webApps`
  );
  const existing = (list.apps || []).find((a) => a.displayName === 'AstraVeda Web');
  if (existing) {
    console.log('Web app exists:', existing.appId);
    return existing;
  }
  console.log('Creating Web app...');
  const created = await api(
    client,
    'POST',
    `https://firebase.googleapis.com/v1beta1/projects/${PROJECT_ID}/webApps`,
    { displayName: 'AstraVeda Web' }
  );
  if (created.name && created.name.includes('operations')) {
    let op = created;
    for (let i = 0; i < 20; i++) {
      await new Promise((r) => setTimeout(r, 1500));
      op = await api(client, 'GET', `https://firebase.googleapis.com/v1beta1/${created.name}`);
      if (op.done) break;
    }
    if (!op.response) throw new Error('Web app create did not finish');
    console.log('Web app created:', op.response.appId);
    return op.response;
  }
  console.log('Web app created:', created.appId);
  return created;
}

async function getAndroidConfig(client, appId) {
  const data = await api(
    client,
    'GET',
    `https://firebase.googleapis.com/v1beta1/projects/${PROJECT_ID}/androidApps/${appId}/config`
  );
  // Returns { configFileContents: base64, ... } or raw
  if (data.configFileContents) {
    return Buffer.from(data.configFileContents, 'base64').toString('utf8');
  }
  return JSON.stringify(data, null, 2);
}

async function getWebConfig(client, appId) {
  return api(
    client,
    'GET',
    `https://firebase.googleapis.com/v1beta1/projects/${PROJECT_ID}/webApps/${appId}/config`
  );
}

async function enableEmailPassword(client) {
  console.log('Enabling Email/Password auth...');
  // Identity Platform / Identity Toolkit config
  try {
    await api(
      client,
      'PATCH',
      `https://identitytoolkit.googleapis.com/admin/v2/projects/${PROJECT_ID}/config?updateMask=signIn.email`,
      {
        signIn: {
          email: {
            enabled: true,
            passwordRequired: true,
          },
        },
      }
    );
    console.log('Email/Password enabled');
  } catch (err) {
    console.warn('Email enable warning:', err.message);
    // Fallback older endpoint style
    try {
      await api(
        client,
        'PATCH',
        `https://identitytoolkit.googleapis.com/v2/projects/${PROJECT_ID}/config?updateMask=signIn`,
        {
          signIn: {
            email: { enabled: true, passwordRequired: true },
          },
        }
      );
      console.log('Email/Password enabled (fallback)');
    } catch (e2) {
      console.warn('Could not auto-enable Email/Password. Enable it in Console → Authentication.');
      console.warn(e2.message);
    }
  }
}

function writeFirebaseOptions({ android, web }) {
  const androidApiKey =
    android.client?.[0]?.api_key?.[0]?.current_key ||
    android.api_key?.[0]?.current_key ||
    android.apiKey ||
    '';
  const androidAppId = android.client?.[0]?.client_info?.mobilesdk_app_id || android.appId || '';
  const senderId =
    android.project_info?.project_number ||
    web.messagingSenderId ||
    web.projectNumber ||
    '';
  const storageBucket =
    android.project_info?.storage_bucket ||
    web.storageBucket ||
    `${PROJECT_ID}.appspot.com`;

  const webApiKey = web.apiKey || '';
  const webAppId = web.appId || '';
  const authDomain = web.authDomain || `${PROJECT_ID}.firebaseapp.com`;

  const contents = `// Generated by backend/scripts/setupFirebase.js for project ${PROJECT_ID}
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static const bool configured = true;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: '${webApiKey}',
    appId: '${webAppId}',
    messagingSenderId: '${senderId}',
    projectId: '${PROJECT_ID}',
    authDomain: '${authDomain}',
    storageBucket: '${storageBucket}',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: '${androidApiKey}',
    appId: '${androidAppId}',
    messagingSenderId: '${senderId}',
    projectId: '${PROJECT_ID}',
    storageBucket: '${storageBucket}',
  );

  // iOS app not provisioned yet — mirrors Android until you add an iOS app in Console
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: '${androidApiKey}',
    appId: '${androidAppId}',
    messagingSenderId: '${senderId}',
    projectId: '${PROJECT_ID}',
    storageBucket: '${storageBucket}',
    iosBundleId: '${BUNDLE_ID}',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: '${androidApiKey}',
    appId: '${androidAppId}',
    messagingSenderId: '${senderId}',
    projectId: '${PROJECT_ID}',
    storageBucket: '${storageBucket}',
    iosBundleId: '${BUNDLE_ID}',
  );
}
`;

  const out = path.join(ROOT, 'lib', 'firebase_options.dart');
  fs.writeFileSync(out, contents, 'utf8');
  console.log('Wrote', out);
}

async function main() {
  if (!fs.existsSync(SA_PATH)) {
    throw new Error(`Missing ${SA_PATH}`);
  }
  const client = await getClient();

  const androidApp = await ensureAndroidApp(client);
  const webApp = await ensureWebApp(client);

  const androidConfigRaw = await getAndroidConfig(client, androidApp.appId);
  const androidPath = path.join(ROOT, 'android', 'app', 'google-services.json');
  fs.writeFileSync(androidPath, androidConfigRaw, 'utf8');
  console.log('Wrote', androidPath);

  const webConfig = await getWebConfig(client, webApp.appId);
  console.log('Web config keys:', Object.keys(webConfig));

  let androidJson;
  try {
    androidJson = JSON.parse(androidConfigRaw);
  } catch {
    androidJson = {};
  }

  writeFirebaseOptions({ android: androidJson, web: webConfig });
  await enableEmailPassword(client);

  console.log('\\nDone. Next: rebuild Flutter app and restart Node backend.');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
