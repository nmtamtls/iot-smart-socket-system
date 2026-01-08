// package com.nguyenminhtam.lab306n.service;

// import org.springframework.stereotype.Service;

// @Service
// public class MqttDataService {
//     // Biến lưu trữ dữ liệu JSON nhận được từ topic /status
//     private String latestStatus = "{\"message\": \"Chưa có dữ liệu từ thiết bị\"}";

//     public void setLatestStatus(String status) {
//         this.latestStatus = status;
//     }

//     public String getLatestStatus() {
//         return latestStatus;
//     }
// }

package com.nguyenminhtam.lab306n.service;

import com.nguyenminhtam.lab306n.config.MyWebSocketHandler;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Service;

@Service
public class MqttDataService {

    @Autowired
    @Lazy // Bắt buộc có @Lazy để tránh lỗi khởi động Bean
    private MyWebSocketHandler webSocketHandler;

    private String latestStatus = "{\"message\": \"Chưa có dữ liệu\"}";

    public void setLatestStatus(String status) {
        this.latestStatus = status;
        // Đẩy tin nhắn xuống App/Web qua WebSocket handler của mình
        if (webSocketHandler != null) {
            webSocketHandler.broadcast(status);
        }
    }

    public String getLatestStatus() {
        return latestStatus;
    }
}