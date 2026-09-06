// test_rules.js - Tests for Issue #15 Firestore Security Rules

const PROJECT_ID = process.env.GCLOUD_PROJECT || 'vipto-india';
const BASE_URL = `http://127.0.0.1:8080/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

async function runTests() {
  console.log("==================================================");
  console.log(`   Vipto Issue #15: Firestore Rules Verification  `);
  console.log(`   Target Project: ${PROJECT_ID}                 `);
  console.log("==================================================\n");

  let passed = 0;
  let failed = 0;

  async function test(name, fn) {
    process.stdout.write(`TEST: ${name} ... `);
    try {
      const result = await fn();
      if (result.success) {
        console.log(`PASS [${result.status}] - ${result.message}`);
        passed++;
      } else {
        console.log(`FAIL [${result.status}] - ${result.message}`);
        if (result.body) {
          console.log(`       Details: ${result.body}`);
        }
        failed++;
      }
    } catch (err) {
      console.log(`ERROR - ${err.message}`);
      failed++;
    }
  }

  // 1. Read test: Read collection
  await test("1. Allowed Read: Anyone can read products collection", async () => {
    const res = await fetch(`${BASE_URL}/products`);
    const body = await res.text();
    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200 ? "Read allowed as expected" : `Unexpected status`,
      body: res.status !== 200 ? body : null
    };
  });

  // 2. Allowed Create: Valid shopId
  const validDocId = `test_product_${Date.now()}`;
  await test("2. Allowed Create: Product with valid non-empty shopId", async () => {
    const res = await fetch(`${BASE_URL}/products?documentId=${validDocId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "+919876543210" },
          name: { stringValue: "Embroidered Kurti" },
          category: { stringValue: "Women Clothing" },
          price: { stringValue: "799" },
          createdAt: { stringValue: new Date().toISOString() }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200 ? "Document created successfully" : `Failed`,
      body: res.status !== 200 ? body : null
    };
  });

  // 3. Blocked Create: Missing shopId
  await test("3. Blocked Create: Product missing shopId field", async () => {
    const res = await fetch(`${BASE_URL}/products`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Invalid Product Without shopId" },
          price: { stringValue: "499" }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403 ? "Correctly blocked (PERMISSION_DENIED)" : `Unexpected status`,
      body: res.status !== 403 ? body : null
    };
  });

  // 4. Blocked Create: Empty shopId
  await test("4. Blocked Create: Product with empty string shopId", async () => {
    const res = await fetch(`${BASE_URL}/products`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "" },
          name: { stringValue: "Invalid Product With Empty shopId" }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403 ? "Correctly blocked (PERMISSION_DENIED)" : `Unexpected status`,
      body: res.status !== 403 ? body : null
    };
  });

  // 5. Blocked Create: Non-string shopId
  await test("5. Blocked Create: Product with non-string shopId (integer)", async () => {
    const res = await fetch(`${BASE_URL}/products`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { integerValue: 9876543210 },
          name: { stringValue: "Invalid Product With Integer shopId" }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403 ? "Correctly blocked (PERMISSION_DENIED)" : `Unexpected status`,
      body: res.status !== 403 ? body : null
    };
  });

  // 6. Allowed Update: Preserving valid shopId
  await test("6. Allowed Update: Update product keeping the same shopId", async () => {
    const res = await fetch(`${BASE_URL}/products/${validDocId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "+919876543210" },
          name: { stringValue: "Embroidered Kurti - Updated" },
          price: { stringValue: "899" }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200 ? "Update allowed as expected" : `Unexpected status`,
      body: res.status !== 200 ? body : null
    };
  });

  // 7. Blocked Update: Changing shopId to different seller
  await test("7. Blocked Update: Reassigning product to a different shopId", async () => {
    const res = await fetch(`${BASE_URL}/products/${validDocId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "+919999999999" }, // Different seller
          name: { stringValue: "Hijacked Kurti" }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403 ? "Correctly blocked from modifying shopId (PERMISSION_DENIED)" : `Unexpected status`,
      body: res.status !== 403 ? body : null
    };
  });

  // 8. Blocked Update: Removing/emptying shopId on update
  await test("8. Blocked Update: Setting empty shopId on existing product", async () => {
    const res = await fetch(`${BASE_URL}/products/${validDocId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "" },
          name: { stringValue: "Product with Cleared shopId" }
        }
      })
    });
    const body = await res.text();
    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403 ? "Correctly blocked (PERMISSION_DENIED)" : `Unexpected status`,
      body: res.status !== 403 ? body : null
    };
  });

  // 9. Allowed Delete: Product with valid shopId
  await test("9. Allowed Delete: Delete product that has valid shopId", async () => {
    const res = await fetch(`${BASE_URL}/products/${validDocId}`, {
      method: 'DELETE'
    });
    const body = await res.text();
    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200 ? "Delete allowed as expected" : `Unexpected status`,
      body: res.status !== 200 ? body : null
    };
  });

  console.log("\n==================================================");
  console.log(`Summary: ${passed} PASSED, ${failed} FAILED`);
  console.log("==================================================");

  if (failed > 0) {
    process.exit(1);
  }
}

runTests();
