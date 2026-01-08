// package com.nguyenminhtam.lab306n.config;

// import org.eclipse.paho.client.mqttv3.MqttConnectOptions; 
// import org.springframework.context.annotation.Bean; 
// import org.springframework.context.annotation.Configuration; 
// import org.springframework.integration.annotation.ServiceActivator; 
// import org.springframework.integration.channel.DirectChannel; 
// import org.springframework.integration.mqtt.core.DefaultMqttPahoClientFactory; 
// import org.springframework.integration.mqtt.core.MqttPahoClientFactory; 
// import org.springframework.integration.mqtt.inbound.MqttPahoMessageDrivenChannelAdapter; 
// import org.springframework.integration.mqtt.outbound.MqttPahoMessageHandler; 
// import org.springframework.integration.mqtt.support.DefaultPahoMessageConverter; 
// import org.springframework.messaging.MessageChannel; 
// import org.springframework.messaging.MessageHandler; 
// import com.nguyenminhtam.lab306n.model.Telemetry; 
// import com.nguyenminhtam.lab306n.repository.TelemetryRepository; 
// import org.springframework.beans.factory.annotation.Autowired; 
 
// @Configuration 
// public class MqttConfig { 
 
//     private final String brokerUrl = "tcp://localhost:1883"; 
//     private final String clientId = "spring-boot-client"; 
 
//     @Autowired 
//     private TelemetryRepository telemetryRepository; 
 
//     @Bean 
//     public MqttPahoClientFactory mqttClientFactory() { 
//         DefaultMqttPahoClientFactory factory = new DefaultMqttPahoClientFactory(); 
//         MqttConnectOptions options = new MqttConnectOptions(); 
//         options.setServerURIs(new String[] { brokerUrl }); 
//         factory.setConnectionOptions(options); 
//         return factory; 
//     } 
 
//     @Bean 
//     public MessageChannel mqttInputChannel() { 
//           return new DirectChannel(); 
//     } 
 
//     @Bean 
//     public MqttPahoMessageDrivenChannelAdapter inbound() { 
//         MqttPahoMessageDrivenChannelAdapter adapter = new MqttPahoMessageDrivenChannelAdapter(clientId + "_in", 
//                 mqttClientFactory(), "/test/topic"); 
//         adapter.setCompletionTimeout(5000); 
//         adapter.setConverter(new DefaultPahoMessageConverter()); 
//         adapter.setQos(1); 
//         adapter.setOutputChannel(mqttInputChannel()); 
//         return adapter; 
//     } 
 
//     @Bean 
//     @ServiceActivator(inputChannel = "mqttInputChannel") 
//     public MessageHandler handler() { 
//         return message -> { 
//             System.out.println("Received MQTT message: " + message.getPayload()); 
//             Telemetry telemetry = new Telemetry(); 
//             telemetry.setPayload(message.getPayload().toString()); 
//             telemetry.setDeviceId(1L); // You can parse actual deviceId from topic if needed 
//             telemetryRepository.save(telemetry); 
//         }; 
//     } 
 
//     @Bean 
//     @ServiceActivator(inputChannel = "mqttOutboundChannel") 
//     public MessageHandler mqttOutbound() { 
//         MqttPahoMessageHandler messageHandler = new MqttPahoMessageHandler(clientId + "_out", mqttClientFactory()); 
//         messageHandler.setAsync(true); 
//         messageHandler.setDefaultTopic("/test/topic"); 
//         return messageHandler; 
//             } 
 
//     @Bean 
//     public MessageChannel mqttOutboundChannel() { 
//         return new DirectChannel(); 
//     } 
// } 

// package com.nguyenminhtam.lab306n.config;

// import org.eclipse.paho.client.mqttv3.MqttConnectOptions; 
// import org.springframework.context.annotation.Bean; 
// import org.springframework.context.annotation.Configuration; 
// import org.springframework.integration.annotation.ServiceActivator; 
// import org.springframework.integration.channel.DirectChannel; 
// import org.springframework.integration.mqtt.core.DefaultMqttPahoClientFactory; 
// import org.springframework.integration.mqtt.core.MqttPahoClientFactory; 
// import org.springframework.integration.mqtt.inbound.MqttPahoMessageDrivenChannelAdapter; 
// import org.springframework.integration.mqtt.outbound.MqttPahoMessageHandler; 
// import org.springframework.integration.mqtt.support.DefaultPahoMessageConverter; 
// import org.springframework.integration.mqtt.support.MqttHeaders; // Thêm import này
// import org.springframework.messaging.MessageChannel; 
// import org.springframework.messaging.MessageHandler; 
// import com.nguyenminhtam.lab306n.model.Telemetry; 
// import com.nguyenminhtam.lab306n.repository.TelemetryRepository; 
// import com.nguyenminhtam.lab306n.service.MqttDataService; // Thêm import này
// import org.springframework.beans.factory.annotation.Autowired; 
 
// @Configuration 
// public class MqttConfig { 
 
//     private final String brokerUrl = "tcp://localhost:1883"; 
//     private final String clientId = "spring-boot-client"; 
 
//     @Autowired 
//     private TelemetryRepository telemetryRepository; 

//     @Autowired 
//     private MqttDataService mqttDataService; // Tiêm Service để lưu trạng thái tạm thời
 
//     @Bean 
//     public MqttPahoClientFactory mqttClientFactory() { 
//         DefaultMqttPahoClientFactory factory = new DefaultMqttPahoClientFactory(); 
//         MqttConnectOptions options = new MqttConnectOptions(); 
//         options.setServerURIs(new String[] { brokerUrl }); 
//         // Đảm bảo kết nối ổn định
//         options.setAutomaticReconnect(true);
//         options.setCleanSession(true);
//         factory.setConnectionOptions(options); 
//         return factory; 
//     } 
 
//     @Bean 
//     public MessageChannel mqttInputChannel() { 
//           return new DirectChannel(); 
//     } 
 
//     @Bean 
//     public MqttPahoMessageDrivenChannelAdapter inbound() { 
//         // Bổ sung thêm topic "home/relay/status" để lắng nghe dữ liệu từ ESP32
//         MqttPahoMessageDrivenChannelAdapter adapter = new MqttPahoMessageDrivenChannelAdapter(
//                 clientId + "_in", 
//                 mqttClientFactory(), 
//                 "/test/topic", 
//                 "home/relay/status"); // Lắng nghe topic status của ESP32
        
//         adapter.setCompletionTimeout(5000); 
//         adapter.setConverter(new DefaultPahoMessageConverter()); 
//         adapter.setQos(1); 
//         adapter.setOutputChannel(mqttInputChannel()); 
//         return adapter; 
//     } 
 
//     @Bean 
//     @ServiceActivator(inputChannel = "mqttInputChannel") 
//     public MessageHandler handler() { 
//         return message -> { 
//             String payload = message.getPayload().toString();
//             // Lấy tên topic thực tế nhận được từ Header
//             String receivedTopic = (String) message.getHeaders().get(MqttHeaders.RECEIVED_TOPIC);

//             // System.out.println("MQTT Inbound [" + receivedTopic + "]: " + payload); 

//             // Kiểm tra nếu tin nhắn đến từ topic status thì cập nhật vào MqttDataService cho Postman
//             if ("home/relay/status".equals(receivedTopic)) {
//                 mqttDataService.setLatestStatus(payload);
//             }

//             // Lưu lịch sử vào Database như cũ
//             Telemetry telemetry = new Telemetry(); 
//             telemetry.setPayload(payload); 
//             telemetry.setDeviceId(1L); 
//             telemetryRepository.save(telemetry); 
//         }; 
//     } 
 
//     @Bean 
//     @ServiceActivator(inputChannel = "mqttOutboundChannel") 
//     public MessageHandler mqttOutbound() { 
//         MqttPahoMessageHandler messageHandler = new MqttPahoMessageHandler(clientId + "_out", mqttClientFactory()); 
//         messageHandler.setAsync(true); 
//         messageHandler.setDefaultTopic("/test/topic"); 
//         return messageHandler; 
//     } 
 
//     @Bean 
//     public MessageChannel mqttOutboundChannel() { 
//         return new DirectChannel(); 
//     } 
// }

















package com.nguyenminhtam.lab306n.config;

import org.eclipse.paho.client.mqttv3.MqttConnectOptions; 
import org.springframework.context.annotation.Bean; 
import org.springframework.context.annotation.Configuration; 
import org.springframework.integration.annotation.ServiceActivator; 
import org.springframework.integration.channel.DirectChannel; 
import org.springframework.integration.mqtt.core.DefaultMqttPahoClientFactory; 
import org.springframework.integration.mqtt.core.MqttPahoClientFactory; 
import org.springframework.integration.mqtt.inbound.MqttPahoMessageDrivenChannelAdapter; 
import org.springframework.integration.mqtt.outbound.MqttPahoMessageHandler; 
import org.springframework.integration.mqtt.support.DefaultPahoMessageConverter; 
import org.springframework.integration.mqtt.support.MqttHeaders; 
import org.springframework.messaging.MessageChannel; 
import org.springframework.messaging.MessageHandler; 
import com.nguyenminhtam.lab306n.model.Telemetry; 
import com.nguyenminhtam.lab306n.repository.TelemetryRepository; 
import com.nguyenminhtam.lab306n.service.MqttDataService; 
import org.springframework.beans.factory.annotation.Autowired; 
import org.springframework.context.annotation.Lazy;

@Configuration 
public class MqttConfig { 
 
    private final String brokerUrl = "tcp://localhost:1883"; 
    private final String clientId = "spring-boot-client"; 
 
    @Autowired 
    private TelemetryRepository telemetryRepository; 

    @Autowired 
    private MqttDataService mqttDataService; 

    @Autowired
    @Lazy
    private MyWebSocketHandler webSocketHandler;
 
    @Bean 
    public MqttPahoClientFactory mqttClientFactory() { 
        DefaultMqttPahoClientFactory factory = new DefaultMqttPahoClientFactory(); 
        MqttConnectOptions options = new MqttConnectOptions(); 
        options.setServerURIs(new String[] { brokerUrl }); 
        options.setAutomaticReconnect(true);
        options.setCleanSession(true);
        factory.setConnectionOptions(options); 
        return factory; 
    } 
 
    @Bean 
    public MessageChannel mqttInputChannel() { 
          return new DirectChannel(); 
    } 
 
    @Bean 
    public MqttPahoMessageDrivenChannelAdapter inbound() { 
        // LẮNG NGHE CẢ TOPIC ĐIỀU KHIỂN VÀ TRẠNG THÁI
        MqttPahoMessageDrivenChannelAdapter adapter = new MqttPahoMessageDrivenChannelAdapter(
                clientId + "_in", 
                mqttClientFactory(), 
                "home/relay",        // Nghe lệnh từ MQTTX/Thiết bị
                "home/relay/status"  // Nghe trạng thái từ ESP32
        ); 
        
        adapter.setCompletionTimeout(5000); 
        adapter.setConverter(new DefaultPahoMessageConverter()); 
        adapter.setQos(1); 
        adapter.setOutputChannel(mqttInputChannel()); 
        return adapter; 
    } 
 
    @Bean 
    @ServiceActivator(inputChannel = "mqttInputChannel") 
    public MessageHandler handler() { 
        return message -> { 
            String payload = message.getPayload().toString();
            String receivedTopic = (String) message.getHeaders().get(MqttHeaders.RECEIVED_TOPIC);

            // ĐỒNG BỘ: Đẩy tin nhắn xuống WebSocket bất kể nguồn từ đâu
            if ("home/relay/status".equals(receivedTopic) || "home/relay".equals(receivedTopic)) {
                mqttDataService.setLatestStatus(payload);
                
                if (webSocketHandler != null) {
                    webSocketHandler.broadcast(payload);
                }
            }

            // Lưu Database
            try {
                Telemetry telemetry = new Telemetry(); 
                telemetry.setPayload(payload); 
                telemetry.setDeviceId(1L); 
                telemetryRepository.save(telemetry); 
            } catch (Exception e) {
                e.printStackTrace();
            }
        }; 
    } 

    @Bean 
    @ServiceActivator(inputChannel = "mqttOutboundChannel") 
    public MessageHandler mqttOutbound() { 
        MqttPahoMessageHandler messageHandler = new MqttPahoMessageHandler(clientId + "_out", mqttClientFactory()); 
        messageHandler.setAsync(true); 
        return messageHandler; 
    } 

    @Bean 
    public MessageChannel mqttOutboundChannel() { 
        return new DirectChannel(); 
    } 
}