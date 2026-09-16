// test_rules.js - Firestore Security Rules Verification

const PROJECT_ID = process.env.GCLOUD_PROJECT || 'vipto-india';
const BASE_URL = `http://127.0.0.1:8080/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

async function runTests() {
  console.log("==================================================");
  console.log(`   Vipto Firestore Rules Verification  `);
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

    // ==================================================
  // Issue #31: Requests CREATE Tests
  // ==================================================

  const validRequestId = `test_request_${Date.now()}`;

  // 10. Allowed Create: Valid request
  await test("10. Allowed Create: Valid pending request", async () => {
    const res = await fetch(`${BASE_URL}/requests?documentId=${validRequestId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "test_product_001" },
          shopId: { stringValue: "+919876543210" },
          userId: { stringValue: "test_buyer_001" },
          buyerPhone: { stringValue: "+919876543211" },
          status: { stringValue: "pending" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Embroidered Kurti" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/kurti.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Valid request created successfully"
        : "Valid request was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 11. Blocked Create: Invalid initial status
  await test("11. Blocked Create: Request with status confirmed", async () => {
    const res = await fetch(`${BASE_URL}/requests`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "test_product_002" },
          shopId: { stringValue: "+919876543210" },
          userId: { stringValue: "test_buyer_001" },
          buyerPhone: { stringValue: "+919876543211" },
          status: { stringValue: "confirmed" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Embroidered Kurti" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/kurti.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked invalid initial status"
        : "Unexpected status",
      body: res.status !== 403 ? body : null
    };
  });

  // 12. Blocked Create: Missing productId
  await test("12. Blocked Create: Request missing productId", async () => {
    const res = await fetch(`${BASE_URL}/requests`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "+919876543210" },
          userId: { stringValue: "test_buyer_001" },
          buyerPhone: { stringValue: "+919876543211" },
          status: { stringValue: "pending" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Embroidered Kurti" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/kurti.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked missing productId"
        : "Unexpected status",
      body: res.status !== 403 ? body : null
    };
  });

  // 13. Blocked Create: Missing shopId
  await test("13. Blocked Create: Request missing shopId", async () => {
    const res = await fetch(`${BASE_URL}/requests`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "test_product_003" },
          userId: { stringValue: "test_buyer_001" },
          buyerPhone: { stringValue: "+919876543211" },
          status: { stringValue: "pending" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Embroidered Kurti" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/kurti.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked missing shopId"
        : "Unexpected status",
      body: res.status !== 403 ? body : null
    };
  });

  // 14. Blocked Create: Missing userId
  await test("14. Blocked Create: Request missing userId", async () => {
    const res = await fetch(`${BASE_URL}/requests`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "test_product_004" },
          shopId: { stringValue: "+919876543210" },
          buyerPhone: { stringValue: "+919876543211" },
          status: { stringValue: "pending" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Embroidered Kurti" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/kurti.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked missing userId"
        : "Unexpected status",
      body: res.status !== 403 ? body : null
    };
  });

  // 15. Blocked Create: Missing buyerPhone
  await test("15. Blocked Create: Request missing buyerPhone", async () => {
    const res = await fetch(`${BASE_URL}/requests`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "test_product_005" },
          shopId: { stringValue: "+919876543210" },
          userId: { stringValue: "test_buyer_001" },
          status: { stringValue: "pending" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Embroidered Kurti" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/kurti.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked missing buyerPhone"
        : "Unexpected status",
      body: res.status !== 403 ? body : null
    };
  });

   // ==================================================
  // Issue #31: Requests UPDATE Tests
  // ==================================================

  // 16. Blocked Update: Change buyerPhone
  await test("16. Blocked Update: changing buyerPhone", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=buyerPhone`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          buyerPhone: { stringValue: "+911111111111" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked buyerPhone modification"
        : "buyerPhone modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 17. Blocked Update: Change shopId
  await test("17. Blocked Update: changing shopId", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=shopId`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopId: { stringValue: "+911234567890" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked shopId modification"
        : "shopId modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 18. Blocked Update: Change productId
  await test("18. Blocked Update: changing productId", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=productId`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "different_product" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked productId modification"
        : "productId modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 19. Blocked Update: Change userId
  await test("19. Blocked Update: changing userId", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=userId`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          userId: { stringValue: "different_buyer" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked userId modification"
        : "userId modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 20. Blocked Update: Change createdAt
  await test("20. Blocked Update: changing createdAt", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=createdAt`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          createdAt: { stringValue: "2020-01-01T00:00:00.000Z" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked createdAt modification"
        : "createdAt modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 21. Blocked Update: Change productName
  await test("21. Blocked Update: changing productName", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=productName`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productName: { stringValue: "Fake Product Name" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked productName modification"
        : "productName modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 22. Blocked Update: Change shopName
  await test("22. Blocked Update: changing shopName", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=shopName`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          shopName: { stringValue: "Fake Shop Name" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked shopName modification"
        : "shopName modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 23. Blocked Update: Change imageUrl
  await test("23. Blocked Update: changing imageUrl", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=imageUrl`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          imageUrl: { stringValue: "https://example.com/fake.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked imageUrl modification"
        : "imageUrl modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 24. Allowed Update: pending -> confirmed
  await test("24. Allowed Update: pending -> confirmed", async () => {
    const res = await fetch(
      `${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=status&updateMask.fieldPaths=respondedAt`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            status: { stringValue: "confirmed" },
            respondedAt: { timestampValue: new Date().toISOString() }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Pending request confirmed successfully"
        : "Pending -> confirmed was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // Create a second request so we can independently test pending -> rejected
  const rejectedRequestId = `test_request_rejected_${Date.now()}`;

  await test("25. Setup: Create second pending request", async () => {
    const res = await fetch(`${BASE_URL}/requests?documentId=${rejectedRequestId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          productId: { stringValue: "test_product_006" },
          shopId: { stringValue: "+919876543210" },
          userId: { stringValue: "test_buyer_002" },
          buyerPhone: { stringValue: "+919876543212" },
          status: { stringValue: "pending" },
          createdAt: { stringValue: new Date().toISOString() },
          respondedAt: { stringValue: "" },
          productName: { stringValue: "Test Product 2" },
          shopName: { stringValue: "Test Handicrafts" },
          imageUrl: { stringValue: "https://example.com/product2.jpg" }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Second pending request created successfully"
        : "Failed to create second pending request",
      body: res.status !== 200 ? body : null
    };
  });

  // 26. Allowed Update: pending -> rejected
  await test("26. Allowed Update: pending -> rejected", async () => {
    const res = await fetch(
      `${BASE_URL}/requests/${rejectedRequestId}?updateMask.fieldPaths=status&updateMask.fieldPaths=respondedAt`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            status: { stringValue: "rejected" },
            respondedAt: { timestampValue: new Date().toISOString() }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Pending request rejected successfully"
        : "Pending -> rejected was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 27. Blocked Update: confirmed -> rejected
  await test("27. Blocked Update: confirmed -> rejected", async () => {
    const res = await fetch(
      `${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=status&updateMask.fieldPaths=respondedAt`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            status: { stringValue: "rejected" },
            respondedAt: { timestampValue: new Date().toISOString() }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked confirmed -> rejected"
        : "Invalid status transition was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 28. Allowed Update: Archive confirmed request
  await test("28. Allowed Update: archive confirmed request", async () => {
    const res = await fetch(
      `${BASE_URL}/requests/${validRequestId}?updateMask.fieldPaths=sellerArchivedAt`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            sellerArchivedAt: { timestampValue: new Date().toISOString() }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Confirmed request archived successfully"
        : "Archiving confirmed request was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 29. Blocked Delete: Requests cannot be deleted
  await test("29. Blocked Delete: request deletion", async () => {
    const res = await fetch(`${BASE_URL}/requests/${validRequestId}`, {
      method: 'DELETE'
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked request deletion"
        : "Request deletion was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 30. Allowed Create: Valid buyer user
  await test("30. Allowed Create: Valid buyer user", async () => {
    const buyerId = "test-buyer-001";

    const res = await fetch(`${BASE_URL}/users?documentId=${buyerId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Buyer" },
          phone: { stringValue: "+919999999999" },
          role: { stringValue: "buyer" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Valid buyer created successfully"
        : "Valid buyer creation was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 31. Blocked Create: Buyer missing phone
  await test("31. Blocked Create: Buyer missing phone", async () => {
    const buyerId = "test-buyer-missing-phone";

    const res = await fetch(`${BASE_URL}/users/${buyerId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Buyer" },
          role: { stringValue: "buyer" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked buyer without phone"
        : "Buyer without phone was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 32. Blocked Create: Buyer with empty phone
  await test("32. Blocked Create: Buyer with empty phone", async () => {
    const buyerId = "test-buyer-empty-phone";

    const res = await fetch(`${BASE_URL}/users/${buyerId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Buyer" },
          phone: { stringValue: "" },
          role: { stringValue: "buyer" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked buyer with empty phone"
        : "Buyer with empty phone was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 33. Blocked Create: Buyer with seller role
  await test("33. Blocked Create: Buyer with seller role", async () => {
    const buyerId = "test-buyer-wrong-role";

    const res = await fetch(`${BASE_URL}/users/${buyerId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Buyer" },
          phone: { stringValue: "+918888888888" },
          role: { stringValue: "seller" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked buyer with seller role"
        : "Invalid buyer role was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 34. Blocked Create: Buyer missing createdAt
  await test("34. Blocked Create: Buyer missing createdAt", async () => {
    const buyerId = "test-buyer-missing-createdAt";

    const res = await fetch(`${BASE_URL}/users/${buyerId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Buyer" },
          phone: { stringValue: "+917777777777" },
          role: { stringValue: "buyer" },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked buyer without createdAt"
        : "Buyer without createdAt was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 35. Blocked Update: Changing buyer phone
  await test("35. Blocked Update: changing buyer phone", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-buyer-001?updateMask.fieldPaths=phone`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            phone: { stringValue: "+916666666666" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked phone modification"
        : "Phone modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 36. Blocked Update: Changing buyer role
  await test("36. Blocked Update: changing buyer role", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-buyer-001?updateMask.fieldPaths=role`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            role: { stringValue: "seller" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked role modification"
        : "Role modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 37. Blocked Update: Changing buyer createdAt
  await test("37. Blocked Update: changing buyer createdAt", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-buyer-001?updateMask.fieldPaths=createdAt`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            createdAt: { stringValue: "2000-01-01T00:00:00.000Z" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked createdAt modification"
        : "createdAt modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 38. Allowed Update: Changing buyer name
  await test("38. Allowed Update: changing buyer name", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-buyer-001?updateMask.fieldPaths=name`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            name: { stringValue: "Updated Buyer Name" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Buyer name updated successfully"
        : "Buyer name update was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 39. Allowed Update: Updating buyer location
  await test("39. Allowed Update: updating buyer location", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-buyer-001?updateMask.fieldPaths=location`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            location: {
              mapValue: {
                fields: {
                  lat: { stringValue: "18.5204" },
                  lng: { stringValue: "73.8567" }
                }
              }
            }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Buyer location updated successfully"
        : "Buyer location update was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 40. Blocked Delete: Buyer users cannot be deleted
  await test("40. Blocked Delete: buyer deletion", async () => {
    const res = await fetch(`${BASE_URL}/users/test-buyer-001`, {
      method: 'DELETE'
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked buyer deletion"
        : "Buyer deletion was allowed",
      body: res.status !== 403 ? body : null
    };
  });

    // 41. Allowed Read: Seller profile
  await test("41. Allowed Read: Seller profile", async () => {
    const sellerId = "test-seller-001";

    // Create seller first
    await fetch(`${BASE_URL}/users?documentId=${sellerId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Seller" },
          phone: { stringValue: "+911111111111" },
          role: { stringValue: "seller" },
          category: { stringValue: "Handicrafts" },
          address: { stringValue: "Pune" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const res = await fetch(`${BASE_URL}/users/${sellerId}`);
    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Seller profile read successfully"
        : "Seller profile read was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 42. Allowed Read: Buyer profile
  await test("42. Allowed Read: Buyer profile", async () => {
  const buyerId = "test-buyer-001";

  const res = await fetch(`${BASE_URL}/users/${buyerId}`, {
    method: 'GET'
  });

  const body = await res.text();

  return {
    success: res.status === 200,
    status: res.status,
    message: res.status === 200
      ? "Correctly allowed buyer profile read"
      : "Buyer profile read was blocked",
    body: res.status !== 200 ? body : null
  };
});

  // 43. Allowed Create: Valid seller user
  await test("43. Allowed Create: Valid seller user", async () => {
    const sellerId = "test-seller-valid";

    const res = await fetch(`${BASE_URL}/users?documentId=${sellerId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "" },
          phone: { stringValue: "+912222222222" },
          role: { stringValue: "seller" },
          category: { stringValue: "" },
          address: { stringValue: "" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Valid seller created successfully"
        : "Valid seller creation was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 44. Blocked Create: Seller missing phone
  await test("44. Blocked Create: Seller missing phone", async () => {
    const sellerId = "test-seller-missing-phone";

    const res = await fetch(`${BASE_URL}/users/${sellerId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "" },
          role: { stringValue: "seller" },
          category: { stringValue: "" },
          address: { stringValue: "" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked seller without phone"
        : "Seller without phone was allowed",
      body: res.status !== 403 ? body : null
    };
  });

   // 45. Blocked Create: Seller missing category
  await test("45. Blocked Create: Seller missing category", async () => {
    const sellerId = "test-seller-missing-category";

    const res = await fetch(`${BASE_URL}/users/${sellerId}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: "Test Seller" },
          phone: { stringValue: "+913333333333" },
          role: { stringValue: "seller" },
          address: { stringValue: "" },
          createdAt: { stringValue: new Date().toISOString() },
          location: {
            mapValue: {
              fields: {
                lat: { stringValue: "" },
                lng: { stringValue: "" }
              }
            }
          }
        }
      })
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked seller without category"
        : "Seller without category was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 46. Blocked Update: Changing seller phone
  await test("46. Blocked Update: changing seller phone", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=phone`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            phone: { stringValue: "+914444444444" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked seller phone modification"
        : "Seller phone modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 47. Blocked Update: Changing seller role
  await test("47. Blocked Update: changing seller role", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=role`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            role: { stringValue: "buyer" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked seller role modification"
        : "Seller role modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 48. Blocked Update: Changing seller createdAt
  await test("48. Blocked Update: changing seller createdAt", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=createdAt`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            createdAt: { stringValue: "2000-01-01T00:00:00.000Z" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked seller createdAt modification"
        : "Seller createdAt modification was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 49. Allowed Update: Changing seller name
  await test("49. Allowed Update: changing seller name", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=name`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            name: { stringValue: "Updated Seller Name" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Seller name updated successfully"
        : "Seller name update was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 50. Allowed Update: Changing seller category
  await test("50. Allowed Update: changing seller category", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=category`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            category: { stringValue: "Electronics" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Seller category updated successfully"
        : "Seller category update was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 51. Allowed Update: Changing seller address
  await test("51. Allowed Update: changing seller address", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=address`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            address: { stringValue: "Mumbai" }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Seller address updated successfully"
        : "Seller address update was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 52. Allowed Update: Updating seller location
  await test("52. Allowed Update: updating seller location", async () => {
    const res = await fetch(
      `${BASE_URL}/users/test-seller-valid?updateMask.fieldPaths=location`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          fields: {
            location: {
              mapValue: {
                fields: {
                  lat: { stringValue: "18.5204" },
                  lng: { stringValue: "73.8567" }
                }
              }
            }
          }
        })
      }
    );

    const body = await res.text();

    return {
      success: res.status === 200,
      status: res.status,
      message: res.status === 200
        ? "Seller location updated successfully"
        : "Seller location update was blocked",
      body: res.status !== 200 ? body : null
    };
  });

  // 53. Blocked Delete: Seller users cannot be deleted
  await test("53. Blocked Delete: seller deletion", async () => {
    const res = await fetch(`${BASE_URL}/users/test-seller-valid`, {
      method: 'DELETE'
    });

    const body = await res.text();

    return {
      success: res.status === 403,
      status: res.status,
      message: res.status === 403
        ? "Correctly blocked seller deletion"
        : "Seller deletion was allowed",
      body: res.status !== 403 ? body : null
    };
  });

  // 54. Allowed Read: Request
  await test("54. Allowed Read: Request", async () => {
  const res = await fetch(`${BASE_URL}/requests/${validRequestId}`, {
    method: 'GET'
  });

  const body = await res.text();

  return {
    success: res.status === 200,
    status: res.status,
    message: res.status === 200
      ? "Correctly allowed request read"
      : "Request read was blocked",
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
