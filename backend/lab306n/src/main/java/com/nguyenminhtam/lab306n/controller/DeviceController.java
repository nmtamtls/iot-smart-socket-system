    // package com.nguyenminhtam.lab306n.controller;

    // import com.nguyenminhtam.lab306n.model.Device; 
    // import com.nguyenminhtam.lab306n.repository.DeviceRepository; 
    // import com.nguyenminhtam.lab306n.service.MqttPublisherService; 
    // import org.springframework.beans.factory.annotation.Autowired; 
    // import org.springframework.integration.mqtt.inbound.MqttPahoMessageDrivenChannelAdapter; 
    // import org.springframework.web.bind.annotation.*; 
    
    // import java.util.List; 
    
    // // @RestController
    // // @RequestMapping("/devices") 
    // // public class DeviceController { 
    
    // //     @Autowired 
    // //     private DeviceRepository deviceRepository; 
    
    // //     @Autowired 
    // //     private MqttPublisherService mqttPublisherService; 
    
    // //     @Autowired 
    // //     private MqttPahoMessageDrivenChannelAdapter mqttAdapter; 
    
    // //     @GetMapping 
    // //     public List<Device> getAllDevices() { 
    // //         return deviceRepository.findAll(); 
    // //     } 
    
    // //     @PostMapping 
    // //     public Device createDevice(@RequestBody Device device) { 
    // //         mqttAdapter.addTopic(device.getTopic(), 1); 
    // //         return deviceRepository.save(device); 
    // //     } 
    
    // //     @PostMapping("/{id}/control") 
    // //     public String controlDevice(@PathVariable Long id, @RequestBody String payload) { 
    // //         Device device = deviceRepository.findById(id).orElse(null); 
    // //         if (device != null) { 
    // //             mqttPublisherService.publish(device.getTopic(), payload); 
    // //             return "Published to " + device.getTopic(); 
    // //         } 
    // //         return "Device not found"; 
    // //     } 
    // // } 
    // @CrossOrigin(origins = "*")
    // @RestController
    // @RequestMapping("/devices")
    // public class DeviceController {

    //     @Autowired
    //     private DeviceRepository deviceRepository;

    //     @Autowired
    //     private MqttPublisherService mqttPublisherService;

    //     @Autowired
    //     private MqttPahoMessageDrivenChannelAdapter mqttAdapter;

    //     /* ========================= GET ALL DEVICES ========================= */

    //     @GetMapping
    //     public List<Device> getAllDevices() {
    //         return deviceRepository.findAll();
    //     }

    //     /* ========================= CREATE DEVICE ========================= */

    //     @PostMapping
    //     public Object createDevice(@RequestBody Device device) {

    //         // Kiểm tra topic có trùng không?
    //         boolean exists = deviceRepository.findAll().stream()
    //                 .anyMatch(d -> d.getTopic().equals(device.getTopic()));

    //         if (exists) {
    //             return "Error: Topic already exists!";
    //         }

    //         // Thêm topic mới vào MQTT adapter
    //         mqttAdapter.addTopic(device.getTopic(), 1);

    //         // Lưu DB
    //         return deviceRepository.save(device);
    //     }

    //     /* ========================= CONTROL DEVICE ========================= */

    //     @PostMapping("/{id}/control")
    //     public String controlDevice(@PathVariable Long id, @RequestBody String payload) {
    //         Device device = deviceRepository.findById(id).orElse(null);

    //         if (device != null) {
    //             mqttPublisherService.publish(device.getTopic(), payload.trim());
    //             return "Published to " + device.getTopic();
    //         }

    //         return "Device not found";
    //     }

    //     /* ========================= CONTROL VIA FIXED TOPICS ========================= */

    //     @PostMapping("home/relay")
    //     public String controlTopic1(@RequestBody String payload) {
    //         mqttPublisherService.publish("home/relay", payload.trim());
    //         return "Sent to home/relay";
    //     }

    //     @PostMapping("/test/topic2")
    //     public String controlTopic2(@RequestBody String payload) {
    //         mqttPublisherService.publish("test/topic2", payload.trim());
    //         return "Sent to test/topic2";
    //     }

    //     /* ========================= PING DEVICE ========================= */
    //     @GetMapping("/ping")
    //     public String ping() {
    //         return "OK";
    //     }
    // }

package com.nguyenminhtam.lab306n.controller;

import com.nguyenminhtam.lab306n.model.Device;
import com.nguyenminhtam.lab306n.repository.DeviceRepository;
import com.nguyenminhtam.lab306n.service.MqttPublisherService;
import com.nguyenminhtam.lab306n.service.MqttDataService; // <--- BỔ SUNG IMPORT NÀY
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.integration.mqtt.inbound.MqttPahoMessageDrivenChannelAdapter;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/devices")
public class DeviceController {

    @Autowired
    private DeviceRepository deviceRepository;

    @Autowired
    private MqttPublisherService mqttPublisherService;

    @Autowired
    private MqttPahoMessageDrivenChannelAdapter mqttAdapter;

    @Autowired // <--- BỔ SUNG TIÊM SERVICE LƯU TRỮ DỮ LIỆU MQTT
    private MqttDataService mqttDataService;

    /* ========================= LẤY TRẠNG THÁI MỚI NHẤT (POSTMAN DÙNG CÁI NÀY) ========================= */
    
    @GetMapping("/status") // <--- ĐỊA CHỈ: GET http://localhost:8080/devices/status
    public String getLatestStatus() {
        // Trả về JSON nhận được từ topic home/relay/status
        return mqttDataService.getLatestStatus();
    }

    /* ========================= GET ALL DEVICES ========================= */

    @GetMapping
    public List<Device> getAllDevices() {
        return deviceRepository.findAll();
    }

    /* ========================= CREATE DEVICE ========================= */

    @PostMapping
    public Object createDevice(@RequestBody Device device) {
        // Kiểm tra topic có trùng không?
        boolean exists = deviceRepository.findAll().stream()
                .anyMatch(d -> d.getTopic().equals(device.getTopic()));

        if (exists) {
            return "Error: Topic already exists!";
        }

        // Thêm topic mới vào MQTT adapter
        mqttAdapter.addTopic(device.getTopic(), 1);

        // Lưu DB
        return deviceRepository.save(device);
    }

    /* ========================= CONTROL DEVICE (THEO ID) ========================= */

    @PostMapping("/{id}/control")
    public String controlDevice(@PathVariable Long id, @RequestBody String payload) {
        Device device = deviceRepository.findById(id).orElse(null);

        if (device != null) {
            mqttPublisherService.publish(device.getTopic(), payload.trim());
            return "Published to " + device.getTopic();
        }

        return "Device not found";
    }

    /* ========================= CONTROL VIA FIXED TOPICS ========================= */

    @PostMapping("/home/relay") // <--- ĐỊA CHỈ: POST http://localhost:8080/devices/home/relay
    public String controlTopic1(@RequestBody String payload) {
        mqttPublisherService.publish("home/relay", payload.trim());
        return "Sent to home/relay";
    }

    @PostMapping("/test/topic2")
    public String controlTopic2(@RequestBody String payload) {
        mqttPublisherService.publish("test/topic2", payload.trim());
        return "Sent to test/topic2";
    }

    /* ========================= PING DEVICE ========================= */
    @GetMapping("/ping")
    public String ping() {
        return "OK";
    }
    /* ========================= DELETE DEVICE ========================= */

    @DeleteMapping("/{id}") // <--- ĐỊA CHỈ: DELETE http://localhost:8080/devices/{id}
    public String deleteDevice(@PathVariable Long id) {
        Device device = deviceRepository.findById(id).orElse(null);

        if (device != null) {
            // 1. Xóa topic khỏi MQTT adapter để không nhận tin nhắn nữa
            mqttAdapter.removeTopic(device.getTopic());
            
            // 2. Xóa khỏi Database
            deviceRepository.deleteById(id);
            
            return "Deleted device: " + device.getName() + " (ID: " + id + ")";
        }

        return "Device not found";
    }
}