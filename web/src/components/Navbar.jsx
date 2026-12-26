export default function Navbar({ logo, user, onLogout }) {
  return (
    <header>
      {logo}
      <span>
        {user.name} · {user.role}
      </span>
      <button onClick={onLogout}>Keluar</button>
    </header>
  );
}
