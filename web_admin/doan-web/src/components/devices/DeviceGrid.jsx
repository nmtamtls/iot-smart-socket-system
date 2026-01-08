import React from 'react';
import { Lamp, Fan, Tv, Speaker, Wind, ThermometerSnowflake } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import DeviceCard from './DeviceCard';
import { useDevices } from '../../context/DeviceContext'; // 1. Import Context chung

const DeviceGrid = () => {
  const navigate = useNavigate();
  const { isOn, toggleLamp } = useDevices(); // 2. Lấy trạng thái thực tế từ Context

  const devices = [
    {
      id: "smartLamp", // Sử dụng ID trùng với key trong Context
      name: "Smart Lamp",
      room: "Living Room",
      icon: Lamp,
      active: isOn, // 3. Dùng biến isOn thay vì status tĩnh
      path: '/app/devices/LampDetail' // Link tới trang LampDetail của bạn
    },
    {
      id: "ac",
      name: "Air Conditioner",
      room: "Bedroom",
      icon: ThermometerSnowflake,
      active: false,
      path: '/app/devices/ac'
    },
    {
      id: "tv",
      name: "Smart TV",
      room: "Living Room",
      icon: Tv,
      active: false,
      path: null
    },
    {
      id: "speaker",
      name: "Audio System",
      room: "Kitchen",
      icon: Speaker,
      active: false,
      path: '/app/devices/speaker'
    },
  ];

  return (
    <section className="py-2 h-full flex flex-col">
      <div className="flex items-center justify-between mb-8 shrink-0">
        <div>
          <h2 className="text-2xl font-black text-slate-800 tracking-tight uppercase italic">Connected Devices</h2>
          <p className="text-sm font-bold text-slate-400 mt-1 italic">Manage your smart home network</p>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto no-scrollbar pb-10">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
          {devices.map((device) => (
            <DeviceCard
              key={device.id}
              title={device.name} // Khớp với props title trong DeviceCard của bạn
              room={device.room}
              icon={device.icon}
              active={device.active} // Truyền trạng thái thực
              onClickCard={() => device.path && navigate(device.path)}
              // Chỉ truyền toggle cho đèn, các thiết bị khác giữ nguyên
              onToggle={() => device.id === "smartLamp" ? toggleLamp() : null}
            />
          ))}

          <button className="border-2 border-dashed border-slate-200 rounded-[2.5rem] flex flex-col items-center justify-center p-6 text-slate-400 hover:border-blue-400 hover:text-blue-500 hover:bg-blue-50/30 transition-all group min-h-[220px]">
            <div className="w-14 h-14 rounded-full bg-slate-50 flex items-center justify-center mb-4 group-hover:bg-blue-100 group-hover:text-blue-600 transition-colors shadow-sm">
              <span className="text-2xl font-light">+</span>
            </div>
            <span className="font-bold text-sm uppercase">Add Device</span>
          </button>
        </div>
      </div>
    </section>
  );
};

export default DeviceGrid;