const base = import.meta.env?.VITE_API_URL || "http://127.0.0.1:8000/api";
export async function apiRequest(path, data) {
  let method = data ? "POST" : "GET";
  if (path === "reports" && data?.id) {
    path += "/" + data.id;
    method = data.action === "Hapus" ? "DELETE" : "PATCH";
  }
  const res = await fetch(base + "/" + path, {
    method,
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      Authorization: "Bearer " + sessionStorage.token,
    },
    body: JSON.stringify(data),
  });
  const json = await res.json();
  if (!res.ok)
    throw Error(
      Object.values(json.errors || {})
        .flat()
        .join(" ") || json.message,
    );
  return json;
}
