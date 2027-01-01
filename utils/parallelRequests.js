// cy.request() sends one request at a time. This sends several at the same moment from Node.
async function sendInParallel(baseUrl, requests) {
  return Promise.all(requests.map(async ({ method, path, token, body }) => {
    const response = await fetch(baseUrl + path, {
      method,
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
      body,
    });
    return { status: response.status, body: await response.json() };
  }));
}

module.exports = { sendInParallel };
