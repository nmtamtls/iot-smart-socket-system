// package com.nguyenminhtam.lab306n.config;

// import com.nguyenminhtam.lab306n.service.MqttPublisherService;
// import org.springframework.beans.factory.annotation.Autowired;
// import org.springframework.context.annotation.Lazy;
// import org.springframework.stereotype.Component;
// import org.springframework.web.socket.CloseStatus;
// import org.springframework.web.socket.TextMessage;
// import org.springframework.web.socket.WebSocketSession;
// import org.springframework.web.socket.handler.TextWebSocketHandler;
// import java.io.IOException;
// import java.util.List;
// import java.util.concurrent.CopyOnWriteArrayList;

// @Component
// public class MyWebSocketHandler extends TextWebSocketHandler {

//     private final List<WebSocketSession> sessions = new CopyOnWriteArrayList<>();

//     @Autowired
//     @Lazy
//     private MqttPublisherService mqttPublisherService;

//     public void broadcast(String message) {
//         for (WebSocketSession session : sessions) {
//             if (session.isOpen()) {
//                 try {
//                     session.sendMessage(new TextMessage(message));
//                 } catch (IOException e) {
//                     e.printStackTrace();
//                 }
//             }
//         }
//     }

//     @Override
//     public void afterConnectionEstablished(WebSocketSession session) {
//         sessions.add(session);
//     }

//     @Override
//     public void afterConnectionClosed(WebSocketSession session, CloseStatus status) {
//         sessions.remove(session);
//     }

//     @Override
//     protected void handleTextMessage(WebSocketSession session, TextMessage message) {
//         String payload = message.getPayload();
//         // Khi Web/App nhấn nút -> Gửi lệnh vào topic điều khiển
//         mqttPublisherService.publish("home/relay", payload);
//         // Đồng bộ các giao diện Web/App khác ngay lập tức
//         broadcast(payload);
//     }
// }





package com.nguyenminhtam.lab306n.config;

import com.nguyenminhtam.lab306n.service.MqttPublisherService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;
import java.io.IOException;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

@Component
public class MyWebSocketHandler extends TextWebSocketHandler {

    // Danh sách quản lý tất cả các kết nối Web và Flutter đang hoạt động
    private final List<WebSocketSession> sessions = new CopyOnWriteArrayList<>();

    @Autowired
    @Lazy
    private MqttPublisherService mqttPublisherService;

    /**
     * Gửi tin nhắn đến tất cả các thiết bị đang kết nối (Web & Flutter)
     */
    public void broadcast(String message) {
        for (WebSocketSession session : sessions) {
            if (session.isOpen()) {
                try {
                    session.sendMessage(new TextMessage(message));
                } catch (IOException e) {
                    System.err.println("Lỗi gửi tin nhắn đến session " + session.getId() + ": " + e.getMessage());
                }
            }
        }
    }

    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        sessions.add(session);
        System.out.println("Thiết bị mới kết nối: " + session.getId() + " | Tổng số thiết bị: " + sessions.size());
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) throws Exception {
        sessions.remove(session);
        System.out.println("Thiết bị ngắt kết nối: " + session.getId() + " | Còn lại: " + sessions.size());
    }

    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) {
        String payload = message.getPayload().trim();
        
        System.out.println("Nhận lệnh từ giao diện (Web/App): " + payload);

        // 1. Đẩy lệnh xuống MQTT ngay lập tức để ESP32 thực hiện
        mqttPublisherService.publish("home/relay", payload);

        // 2. PHẢN HỒI NHANH (Bổ sung): 
        // Thay vì chờ MQTT Broker gửi ngược lại, ta broadcast ngay lập tức 
        // để các giao diện khác (Flutter/Web) cập nhật nút bấm tức thì.
        broadcast(payload); 
    }
}