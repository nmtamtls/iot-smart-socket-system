package com.nguyenminhtam.lab306n.repository;

import com.nguyenminhtam.lab306n.model.Device; 
import org.springframework.data.jpa.repository.JpaRepository; 
 
public interface DeviceRepository extends JpaRepository<Device, Long> { 
} 