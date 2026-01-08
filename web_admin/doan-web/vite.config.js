import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    port: 8000, // Cố định chạy tại localhost:3000
    open: true, // Tự động mở trình duyệt khi bạn gõ lệnh chạy
    host: true, // Cho phép truy cập qua địa chỉ IP nội bộ (tiện để test trên điện thoại)
    strictPort: true, // Nếu port 3000 bị chiếm thì báo lỗi chứ không nhảy sang port khác
  },
});
