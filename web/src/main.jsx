import React, { useState, useEffect } from "react";
import { createRoot } from "react-dom/client";
import "../style.css";
import App from "./App";
import { AuthProvider } from "./auth/AuthContext";
import { BrowserRouter } from "react-router-dom";
createRoot(document.querySelector("#root")).render(
  <BrowserRouter>
    <AuthProvider>
      <App />
    </AuthProvider>
  </BrowserRouter>,
);
