class SocketService {
  constructor() {
    this.socket = null;
    this.url = "";
    this.listeners = [];
  }

  connect(url) {
    if (this.socket && this.socket.readyState === WebSocket.OPEN) return;

    this.url = url;
    this.socket = new WebSocket(url);

    this.socket.onopen = () => console.log("✅ Kết nối Socket thành công!");

    this.socket.onmessage = (event) => {
      let data = event.data;
      // KIỂM TRA AN TOÀN: Chỉ parse nếu dữ liệu là JSON
      try {
        if (typeof event.data === 'string' && (event.data.startsWith('{') || event.data.startsWith('['))) {
            data = JSON.parse(event.data);
        }
      } catch (error) {
        console.warn("Dữ liệu không phải JSON, để nguyên bản:", event.data);
      }
      
      this.listeners.forEach((callback) => callback(data));
    };

    this.socket.onclose = () => {
      console.warn("❌ Mất kết nối. Đang thử lại...");
      setTimeout(() => this.connect(this.url), 5000);
    };

    this.socket.onerror = (error) => console.error("Lỗi Socket:", error);
  }

  send(message) {
    if (this.socket && this.socket.readyState === WebSocket.OPEN) {
      // Nếu message đã là string (như "1") thì gửi luôn, nếu là object thì stringify
      const payload = typeof message === 'object' ? JSON.stringify(message) : String(message);
      this.socket.send(payload);
    }
  }

  subscribe(callback) {
    this.listeners.push(callback);
    return () => {
      this.listeners = this.listeners.filter((l) => l !== callback);
    };
  }
}

const socketService = new SocketService();
export default socketService;