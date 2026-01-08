// package com.nguyenminhtam.lab306n.controller;

// import com.nguyenminhtam.lab306n.model.Telemetry;
// import com.nguyenminhtam.lab306n.repository.TelemetryRepository;
// import org.springframework.beans.factory.annotation.Autowired;
// import org.springframework.web.bind.annotation.*;

// import java.util.List;

// @RestController
// @RequestMapping("/telemetry")
// public class TelemetryController {

//     @Autowired
//     private TelemetryRepository telemetryRepository;

//     // Lấy toàn bộ dữ liệu telemetry
//     @GetMapping
//     public List<Telemetry> getAll() {
//         return telemetryRepository.findAll();
//     }

//     // Lấy dữ liệu theo deviceId
//     @GetMapping("/{deviceId}")
//     public List<Telemetry> getByDevice(@PathVariable Long deviceId) {
//         return telemetryRepository.findByDeviceId(deviceId);
//     }
// }

package com.nguyenminhtam.lab306n.controller;

import com.nguyenminhtam.lab306n.model.Telemetry;
import com.nguyenminhtam.lab306n.repository.TelemetryRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/telemetry")
public class TelemetryController {

    @Autowired
    private TelemetryRepository telemetryRepository;

    /**
     * Lấy dữ liệu telemetry có bộ lọc theo range thời gian
     * Endpoint: GET /telemetry?range=today
     */
    @GetMapping
    public List<Telemetry> getTelemetry(@RequestParam(required = false, defaultValue = "all") String range) {
        LocalDateTime startDate;

        switch (range.toLowerCase()) {
            case "today":
                // Từ 00:00:00 ngày hôm nay
                startDate = LocalDateTime.now().withHour(0).withMinute(0).withSecond(0);
                return telemetryRepository.findAllWithTimestampAfter(startDate);

            case "this_week":
                // 7 ngày gần nhất
                startDate = LocalDateTime.now().minusDays(7);
                return telemetryRepository.findAllWithTimestampAfter(startDate);

            case "last_month":
                // 30 ngày gần nhất
                startDate = LocalDateTime.now().minusMonths(1);
                return telemetryRepository.findAllWithTimestampAfter(startDate);

            case "last_3_months":
                startDate = LocalDateTime.now().minusMonths(3);
                return telemetryRepository.findAllWithTimestampAfter(startDate);

            case "last_6_months":
                startDate = LocalDateTime.now().minusMonths(6);
                return telemetryRepository.findAllWithTimestampAfter(startDate);

            case "all":
            default:
                // Nếu là "all" hoặc không khớp, trả về 1000 bản ghi mới nhất để tránh quá tải
                return telemetryRepository.findRecent(1000);
        }
    }

    // Lấy dữ liệu theo deviceId
    // Endpoint: GET /telemetry/device/1
    @GetMapping("/device/{deviceId}")
    public List<Telemetry> getByDevice(@PathVariable Long deviceId) {
        return telemetryRepository.findByDeviceId(deviceId);
    }
}