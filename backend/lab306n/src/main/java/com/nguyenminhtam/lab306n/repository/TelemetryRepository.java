// package com.nguyenminhtam.lab306n.repository;


// import com.nguyenminhtam.lab306n.model.Telemetry; 
// import org.springframework.data.jpa.repository.JpaRepository; 
 
// import java.util.List; 
 
// public interface TelemetryRepository extends JpaRepository<Telemetry, Long> { 
//     List<Telemetry> findByDeviceId(Long deviceId); 
// } 



package com.nguyenminhtam.lab306n.repository;

import com.nguyenminhtam.lab306n.model.Telemetry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface TelemetryRepository extends JpaRepository<Telemetry, Long> {

    // 1. Tìm theo Device ID (đã có của bạn)
    List<Telemetry> findByDeviceId(Long deviceId);

    // 2. Lấy dữ liệu trong một khoảng thời gian (Dùng cho Today, This Week, Last Month)
    // Giả sử thực thể Telemetry của bạn có trường 'timestamp' kiểu LocalDateTime
    @Query("SELECT t FROM Telemetry t WHERE t.timestamp >= :startDate ORDER BY t.timestamp DESC")
    List<Telemetry> findAllWithTimestampAfter(@Param("startDate") LocalDateTime startDate);

    // 3. Lấy N bản ghi mới nhất (Native Query như bạn đã viết nhưng sửa lỗi trùng lặp interface)
    @Query(value = "SELECT * FROM telemetry ORDER BY timestamp DESC LIMIT :limit", nativeQuery = true)
    List<Telemetry> findRecent(@Param("limit") int limit);
}