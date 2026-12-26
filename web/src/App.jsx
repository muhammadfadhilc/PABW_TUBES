import { Routes, Route, Navigate } from "react-router-dom";
import ProtectedRoute from "./routes/ProtectedRoute";
import { useAuth } from "./auth/AuthContext";
import PengaduanPage from "./pages/PengaduanPage";
export default function App() {
  const { token } = useAuth();
  return (
    <Routes>
      <Route
        path="/login"
        element={token ? <Navigate to="/" replace /> : <PengaduanPage />}
      />
      <Route
        path="/"
        element={
          <ProtectedRoute>
            <PengaduanPage />
          </ProtectedRoute>
        }
      />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
