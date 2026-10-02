async function testApi() {
  console.log("--- 1. Testing Invalid Login ---");
  const badRes = await fetch("http://localhost:3001/api/auth/login", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ username: "wrong", password: "invalid" }),
  });
  console.log("Status:", badRes.status, await badRes.json());

  console.log("\n--- 2. Testing Valid Admin Login ---");
  const goodRes = await fetch("http://localhost:3001/api/auth/login", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ username: "admin", password: "admin@vipto2026" }),
  });
  console.log("Status:", goodRes.status);
  const cookieHeader = goodRes.headers.get("set-cookie");
  console.log("Set-Cookie Header present:", !!cookieHeader);
  console.log("Response Body:", await goodRes.json());

  console.log("\n--- 3. Testing Session with Cookie ---");
  const sessionRes = await fetch("http://localhost:3001/api/auth/session", {
    headers: {
      cookie: cookieHeader || "",
    },
  });
  console.log("Session Status:", sessionRes.status, await sessionRes.json());

  console.log("\n--- 4. Testing Next.js Pages Render ---");
  const pages = ["/login", "/", "/sellers", "/users", "/products", "/requests"];
  for (const page of pages) {
    const pRes = await fetch(`http://localhost:3001${page}`, {
      headers: { cookie: cookieHeader || "" },
    });
    console.log(`Page [${page}] Response Status:`, pRes.status);
  }
}

testApi().catch(console.error);
