import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],

  // 👇 IMPORTANT: tell Vite to IGNORE .jac files
  assetsInclude: ["**/*.jac"],

  server: {
    port: 5173,
    strictPort: true
  }
});
