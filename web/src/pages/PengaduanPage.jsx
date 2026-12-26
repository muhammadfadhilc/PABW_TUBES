import React, { useState, useEffect } from "react";
import { apiRequest as api } from "../api/client";
import { useAuth } from "../auth/AuthContext";
import Navbar from "../components/Navbar";
const cats = [
  "Kerusakan jalan",
  "Gangguan drainase tepi jalan",
  "Kerusakan trotoar",
];
export default function PengaduanPage() {
  const { token, login, logout } = useAuth();
  const [d, set] = useState(null),
    [modal, open] = useState(null),
    [search, filter] = useState(""),
    [tab, view] = useState("Pengaduan"),
    [busy, wait] = useState(false);
  const [status, pilih] = useState("Semua");
  const load = () => api("reports").then(set);
  useEffect(() => {
    if (token)
      load().catch((e) => {
        alert(e.message);
        logout();
      });
  }, [token]);
  async function submit(e) {
    e.preventDefault();
    wait(true);
    try {
      const v = Object.fromEntries(new FormData(e.target)),
        a = modal?.a || "Masuk",
        p = modal?.p || {};
      if (v.photo?.size) {
        if (v.photo.size > 5242880) throw Error("Maksimal 5 MB");
        const f = v.photo;
        v.photo = await new Promise((ok, no) => {
          const r = new FileReader();
          r.onload = () => ok(r.result.split(",")[1]);
          r.onerror = no;
          r.readAsDataURL(f);
        });
      } else delete v.photo;
      if (a === "Masuk" || a === "Daftar") {
        if (a === "Daftar") await api("register", v);
        login((await api("login", v)).token);
        return;
      } else if (a.includes("akun"))
        await api("users", {
          ...v,
          id: p.id,
          disable: a === "Nonaktifkan akun",
        });
      else
        await api("reports", { ...v, action: a, id: p.id, version: p.version });
      open(null);
      await load();
    } catch (err) {
      alert(err.message);
    } finally {
      wait(false);
    }
  }
  const a = modal?.a || "Masuk",
    p = modal?.p || {};
  const input = (k, label, type = "text", required = true) => (
    <label>
      {label}
      <input
        required={required}
        type={type}
        name={k}
        defaultValue={p[k]}
        accept={type === "file" ? "image/jpeg,image/png" : undefined}
      />
    </label>
  );
  const select = (k, label, items) => (
    <label>
      {label}
      <select name={k} required defaultValue={p[k]}>
        {items.map(([id, s]) => (
          <option key={id} value={id}>
            {s}
          </option>
        ))}
      </select>
    </label>
  );
  const form = (
    <form key={a} onSubmit={submit}>
      <h2>
        {a === "Masuk"
          ? "Selamat datang"
          : a === "Daftar"
            ? "Daftar sebagai warga"
            : a}
      </h2>
      {!d && (
        <p>
          {a === "Masuk"
            ? "Masuk untuk melihat perkembangan laporan."
            : "Gunakan email aktif untuk membuat akun."}
        </p>
      )}
      {["Masuk", "Daftar", "Buat akun", "Ubah akun"].includes(a) ? (
        <>
          {a !== "Masuk" && input("name", "Nama lengkap")}
          {input("email", "Email", "email")}
          {a !== "Ubah akun" &&
            input("password", "Kata sandi (minimal 10 karakter)", "password")}
          {a === "Buat akun" &&
            select(
              "role",
              "Peran",
              ["admin", "petugas", "kepala"].map((s) => [s, s]),
            )}
        </>
      ) : ["Kirim", "Ubah"].includes(a) ? (
        <>
          {select(
            "category",
            "Kategori",
            cats.map((s) => [s, s]),
          )}
          {input("description", "Uraian (minimal 10 karakter)")}
          {input("address", "Alamat")}
          {input("landmark", "Patokan")}
          <div className="row">
            {input("lat", "Lintang")}
            {input("lng", "Bujur")}
          </div>
          <button
            type="button"
            className="light"
            onClick={(e) => {
              const f = e.target.form;
              navigator.geolocation.getCurrentPosition(
                (x) => {
                  f.lat.value = x.coords.latitude;
                  f.lng.value = x.coords.longitude;
                },
                () => alert("Masukkan koordinat manual."),
              );
            }}
          >
            Gunakan lokasi saya
          </button>
          {input("photo", "Foto JPEG / PNG", "file", a === "Kirim")}
        </>
      ) : ["Hapus", "Dukung", "Nonaktifkan akun"].includes(a) ? (
        <p>Konfirmasi tindakan pada {p.name || "laporan #" + p.id}?</p>
      ) : (
        <>
          {a === "Catat penugasan" &&
            select(
              "worker",
              "Petugas",
              d.users
                .filter((u) => u.role === "petugas" && +u.active)
                .map((u) => [u.id, u.name]),
            )}
          {a === "Perbarui progres" && (
            <>
              {input("progress", "Kemajuan (1–100)", "number")}
              {input("photo", "Foto pekerjaan", "file")}
            </>
          )}
          {input(
            "note",
            a === "Prioritaskan"
              ? "Tingkat prioritas dan alasan"
              : a.startsWith("Catat")
                ? "Referensi dan konfirmasi dinas"
                : "Catatan / alasan",
          )}
        </>
      )}
      <button disabled={busy}>{busy ? "Memproses…" : a}</button>
      <button
        type="button"
        className="light"
        onClick={() => open(d || a === "Daftar" ? null : { a: "Daftar" })}
      >
        {d
          ? "Batal"
          : a === "Daftar"
            ? "Kembali ke login"
            : "Daftar sebagai warga"}
      </button>
    </form>
  );
  const logo = (
    <strong>
      <i>↗</i> RoadWatch
    </strong>
  );
  if (token && !d) return <main>Memuat pengaduan…</main>;
  if (!d)
    return (
      <main className="login">
        <section>
          {logo}
          <h1>
            Laporkan kerusakan.
            <br />
            <em>Pantau perbaikannya.</em>
          </h1>
          <p>Layanan pengaduan infrastruktur Desa Citeureup</p>
          <img src="/citeureup.svg" alt="Ilustrasi jalan di Desa Citeureup" />
        </section>
        {form}
      </main>
    );
  const daftar = d.reports.filter((x) => tab !== "Milik saya" || x.mine);
  const rows = daftar.filter(
    (x) =>
      (status === "Semua" || status === x.status) &&
      [x.category, x.address, x.status, x.id]
        .join(" ")
        .toLowerCase()
        .includes(search.toLowerCase()),
  );
  return (
    <>
      <Navbar
        logo={logo}
        user={d}
        onLogout={async () => {
          await api("logout").catch(() => {});
          logout();
        }}
      />
      <main>
        <section className="banner">
          <small>DESA CITEUREUP</small>
          <h1>{tab}</h1>
          {tab === "Pengguna" ? (
            <p>{d.users.length} akun terdaftar</p>
          ) : (
            <div className="angka">
              <span>
                <b>{daftar.length}</b> Laporan
              </span>
              <span>
                <b>
                  {
                    daftar.filter(
                      (x) => !["Selesai", "Ditolak"].includes(x.status),
                    ).length
                  }
                </b>{" "}
                Aktif
              </span>
              <span>
                <b>{daftar.filter((x) => x.status === "Selesai").length}</b>{" "}
                Selesai
              </span>
            </div>
          )}
        </section>
        <nav>
          {[
            "Pengaduan",
            ...(d.role === "warga" ? ["Milik saya"] : []),
            ...(d.role === "super" ? ["Pengguna"] : []),
          ].map((t) => (
            <button
              key={t}
              className={tab === t ? "" : "light"}
              onClick={() => {
                view(t);
                pilih("Semua");
                filter("");
              }}
            >
              {t}
            </button>
          ))}
          <button
            className="light"
            onClick={() => load().catch((e) => alert(e.message))}
          >
            Muat ulang
          </button>
          {d.role === "warga" && (
            <button onClick={() => open({ a: "Kirim" })}>
              + Buat pengaduan
            </button>
          )}
        </nav>
        {tab === "Pengguna" ? (
          <>
            <button onClick={() => open({ a: "Buat akun" })}>
              + Akun internal
            </button>
            {d.users.map((u) => (
              <article key={u.id}>
                <b>{u.name}</b> · {u.role} · {+u.active ? "Aktif" : "Nonaktif"}{" "}
                {["admin", "petugas", "kepala"].includes(u.role) && (
                  <nav>
                    {["Ubah akun", "Nonaktifkan akun"].map((a) => (
                      <button key={a} onClick={() => open({ a, p: u })}>
                        {a}
                      </button>
                    ))}
                  </nav>
                )}
              </article>
            ))}
          </>
        ) : (
          <>
            <div className="cari">
              <input
                aria-label="Cari pengaduan"
                placeholder="Cari lokasi, kategori, nomor atau status…"
                value={search}
                onChange={(e) => filter(e.target.value)}
              />
              <select
                aria-label="Filter status"
                value={status}
                onChange={(e) => pilih(e.target.value)}
              >
                <option value="Semua">Semua status</option>
                {[...new Set(daftar.map((x) => x.status))].map((s) => (
                  <option key={s}>{s}</option>
                ))}
              </select>
            </div>
            <p>{rows.length} laporan ditampilkan</p>
            {!rows.length && (
              <article className="kosong">
                <h2>
                  {daftar.length
                    ? "Laporan tidak ditemukan"
                    : "Belum ada pengaduan"}
                </h2>
                {daftar.length
                  ? "Coba ubah kata kunci atau status."
                  : "Laporan baru akan muncul di sini."}
              </article>
            )}
            {rows.map((x) => (
              <article key={x.id}>
                <small>
                  RW-{x.id}　 /　 {x.category}
                </small>
                <h2>{x.address}</h2>
                <p>
                  {x.description} · {x.landmark}
                </p>
                <progress
                  max="100"
                  value={x.progress}
                  aria-label="Kemajuan penanganan"
                />
                <b className={"label " + x.status}>
                  {x.status} · {x.progress}%
                </b>
                　{x.supports} dukungan　
                <a
                  target="_blank"
                  rel="noreferrer"
                  href={
                    "https://www.openstreetmap.org/?mlat=" +
                    x.lat +
                    "&mlon=" +
                    x.lng
                  }
                >
                  Lihat peta ↗
                </a>
                {x.history.length > 0 && (
                  <details>
                    <summary>Riwayat penanganan</summary>
                    {x.history.map((h) => (
                      <p key={h.id}>
                        {h.created_at} · {h.status} · {h.note}{" "}
                        {+h.proof === 1 && (
                          <button
                            className="light"
                            onClick={async () => {
                              try {
                                open({
                                  photo: (await api("photo/" + h.id)).photo,
                                });
                              } catch (e) {
                                alert(e.message);
                              }
                            }}
                          >
                            Foto
                          </button>
                        )}
                      </p>
                    ))}
                  </details>
                )}
                <nav>
                  {x.actions.map((a) => (
                    <button key={a} onClick={() => open({ a, p: x })}>
                      {a}
                    </button>
                  ))}
                </nav>
              </article>
            ))}
          </>
        )}
      </main>
      {modal && (
        <div className="overlay">
          {modal.photo ? (
            <div>
              <img src={"data:image/jpeg;base64," + modal.photo} />
              <button onClick={() => open(null)}>Tutup</button>
            </div>
          ) : (
            form
          )}
        </div>
      )}
    </>
  );
}
