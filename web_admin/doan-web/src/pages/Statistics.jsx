// import React from "react";
// import {
//   AreaChart,
//   Area,
//   XAxis,
//   YAxis,
//   CartesianGrid,
//   Tooltip,
//   ResponsiveContainer,
// } from "recharts";
// import {
//   ArrowLeft,
//   TrendingUp,
//   TrendingDown,
//   ChevronRight,
// } from "lucide-react";

// const data = [
//   { day: "M", usage: 5 },
//   { day: "T", usage: 8 },
//   { day: "W", usage: 6 },
//   { day: "T", usage: 17 },
//   { day: "F", usage: 10 },
//   { day: "S", usage: 11 },
//   { day: "S", usage: 5 },
// ];

// const roomsData = [
//   {
//     name: "Living Room",
//     devices: 4,
//     usage: 20,
//     img: "https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?auto=format&fit=crop&q=80&w=300",
//   },
//   {
//     name: "Bedroom",
//     devices: 4,
//     usage: 20,
//     img: "https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&q=80&w=300",
//   },
//   {
//     name: "Bathroom",
//     devices: 4,
//     usage: 20,
//     img: "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&q=80&w=300",
//   },
// ];

// const Statistics = () => {
//   return (
//     <div className="flex flex-col h-full bg-slate-50 overflow-y-auto pb-10">
//       {/* SECTION 1: DARK DASHBOARD */}
//       <div className="bg-[#1e293b] text-white p-8 rounded-b-[3rem] shadow-2xl">
//         <div className="max-w-6xl mx-auto">
//           {/* Header */}
//           <div className="flex justify-between items-center mb-10">
//             <div className="flex items-center gap-4">
//               <button className="p-2 bg-white/10 rounded-xl hover:bg-white/20 transition-colors">
//                 <ArrowLeft size={20} />
//               </button>
//               <div>
//                 <p className="text-slate-400 text-xs font-medium uppercase tracking-widest">
//                   Statistics
//                 </p>
//                 <h1 className="text-2xl font-bold">Electricity Usage</h1>
//               </div>
//             </div>

//             <div className="flex bg-white/5 p-1 rounded-xl border border-white/10">
//               {["Today", "Week", "Month", "Year", "Quarter"].map((t) => (
//                 <button
//                   key={t}
//                   className={`px-4 py-1.5 rounded-lg text-sm font-bold transition-all ${
//                     t === "Week"
//                       ? "bg-[#facc15] text-slate-900 shadow-lg"
//                       : "text-slate-400 hover:text-white"
//                   }`}
//                 >
//                   {t}
//                 </button>
//               ))}
//             </div>
//           </div>

//           {/* Chart & Summary Cards */}
//           <div className="grid grid-cols-1 lg:grid-cols-4 gap-8">
//             {/* Main Chart */}
//             <div className="lg:col-span-3 h-[350px] relative">
//               <ResponsiveContainer width="100%" height="100%">
//                 <AreaChart data={data}>
//                   <defs>
//                     <linearGradient
//                       id="chartGradient"
//                       x1="0"
//                       y1="0"
//                       x2="0"
//                       y2="1"
//                     >
//                       <stop offset="5%" stopColor="#3b82f6" stopOpacity={0.3} />
//                       <stop offset="95%" stopColor="#3b82f6" stopOpacity={0} />
//                     </linearGradient>
//                   </defs>
//                   <CartesianGrid
//                     strokeDasharray="0"
//                     vertical={false}
//                     stroke="rgba(255,255,255,0.05)"
//                   />
//                   <XAxis
//                     dataKey="day"
//                     axisLine={false}
//                     tickLine={false}
//                     tick={{
//                       fill: "rgba(255,255,255,0.4)",
//                       fontSize: 14,
//                       fontWeight: 500,
//                     }}
//                     dy={20}
//                   />
//                   <YAxis
//                     axisLine={false}
//                     tickLine={false}
//                     tick={{ fill: "rgba(255,255,255,0.4)", fontSize: 12 }}
//                     tickFormatter={(value) => `${value} kW`}
//                   />
//                   <Tooltip
//                     cursor={{ stroke: "#3b82f6", strokeWidth: 2 }}
//                     content={({ active, payload }) => {
//                       if (active && payload && payload.length) {
//                         return (
//                           <div className="bg-white text-slate-900 px-4 py-2 rounded-xl font-bold shadow-xl border-none">
//                             {payload[0].value} kW
//                           </div>
//                         );
//                       }
//                       return null;
//                     }}
//                   />
//                   <Area
//                     type="monotone"
//                     dataKey="usage"
//                     stroke="#3b82f6"
//                     strokeWidth={4}
//                     fill="url(#chartGradient)"
//                     dot={{
//                       fill: "#3b82f6",
//                       strokeWidth: 2,
//                       r: 6,
//                       stroke: "#fff",
//                     }}
//                     activeDot={{ r: 8, strokeWidth: 0 }}
//                   />
//                 </AreaChart>
//               </ResponsiveContainer>
//             </div>

//             {/* Side Statistics Cards */}
//             <div className="flex flex-col gap-4">
//               <div className="bg-white/5 border border-white/10 p-6 rounded-[2rem] flex flex-col justify-between h-full">
//                 <div>
//                   <p className="text-slate-400 text-sm font-medium">
//                     This Week
//                   </p>
//                   <h3 className="text-3xl font-bold mt-1">
//                     50{" "}
//                     <span className="text-sm font-normal text-slate-500">
//                       kW
//                     </span>
//                   </h3>
//                 </div>
//                 <div className="flex items-center gap-1 text-emerald-400 text-sm font-bold mt-4">
//                   <TrendingUp size={16} /> +7.45%
//                 </div>
//               </div>

//               <div className="bg-white/5 border border-white/10 p-6 rounded-[2rem] flex flex-col justify-between h-full">
//                 <div>
//                   <p className="text-slate-400 text-sm font-medium">
//                     Total Loss
//                   </p>
//                   <h3 className="text-3xl font-bold mt-1">
//                     30.2{" "}
//                     <span className="text-sm font-normal text-slate-500">
//                       kW
//                     </span>
//                   </h3>
//                 </div>
//                 <div className="flex items-center gap-1 text-red-400 text-sm font-bold mt-4">
//                   <TrendingDown size={16} /> -3.35%
//                 </div>
//               </div>
//             </div>
//           </div>
//         </div>
//       </div>

//       {/* SECTION 2: ROOMS LIST */}
//       <div className="max-w-6xl mx-auto w-full px-8 mt-12">
//         <div className="flex items-center justify-between mb-6">
//           <h2 className="text-xl font-bold text-slate-800 flex items-center gap-3">
//             Your Rooms{" "}
//             <span className="bg-slate-200 text-slate-600 px-2 py-0.5 rounded-md text-xs">
//               4
//             </span>
//           </h2>
//           <button className="text-blue-600 text-sm font-bold flex items-center gap-1">
//             View all <ChevronRight size={16} />
//           </button>
//         </div>

//         <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
//           {roomsData.map((room, idx) => (
//             <div
//               key={idx}
//               className="bg-white p-4 rounded-[2.5rem] border border-slate-100 shadow-sm hover:shadow-md transition-all group cursor-pointer"
//             >
//               <div className="relative h-40 w-full overflow-hidden rounded-[2rem] mb-4">
//                 <img
//                   src={room.img}
//                   alt={room.name}
//                   className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-500"
//                 />
//                 <div className="absolute inset-0 bg-gradient-to-t from-black/20 to-transparent"></div>
//               </div>
//               <div className="flex justify-between items-end px-2 pb-2">
//                 <div>
//                   <h4 className="font-bold text-slate-800">{room.name}</h4>
//                   <div className="flex items-center gap-2 mt-1">
//                     <span className="w-2 h-2 rounded-full bg-blue-500"></span>
//                     <span className="text-xs text-slate-400 font-medium">
//                       {room.devices} devices
//                     </span>
//                   </div>
//                 </div>
//                 <div className="text-right">
//                   <p className="text-xl font-black text-slate-800">
//                     {room.usage}{" "}
//                     <span className="text-xs font-normal text-slate-400">
//                       kW
//                     </span>
//                   </p>
//                 </div>
//               </div>
//             </div>
//           ))}
//         </div>
//       </div>
//     </div>
//   );
// };

// export default Statistics;

// // import React from 'react';
// // import { AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';
// // import { ArrowLeft, TrendingUp, TrendingDown, ChevronRight } from 'lucide-react';

// // const data = [
// //   { day: 'M', usage: 5 }, { day: 'T', usage: 8 }, { day: 'W', usage: 6 },
// //   { day: 'T', usage: 17 }, { day: 'F', usage: 10 }, { day: 'S', usage: 11 },
// //   { day: 'S', usage: 5 },
// // ];

// // const roomsData = [
// //   { name: 'Living Room', devices: 4, usage: 20, img: 'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?auto=format&fit=crop&q=80&w=300' },
// //   { name: 'Bedroom', devices: 4, usage: 20, img: 'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&q=80&w=300' },
// //   { name: 'Bathroom', devices: 4, usage: 20, img: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&q=80&w=300' },
// // ];

// // const Statistics = () => {
// //   return (
// //     <div className="flex flex-col h-full bg-slate-50 overflow-y-auto pb-10">

// //       {/* SECTION 1: DARK DASHBOARD */}
// //       <div className="bg-[#1e293b] text-white p-8 rounded-b-[3rem] shadow-2xl">
// //         <div className="max-w-6xl mx-auto">
// //           {/* Header */}
// //           <div className="flex justify-between items-center mb-10">
// //             <div className="flex items-center gap-4">
// //               <button className="p-2 bg-white/10 rounded-xl hover:bg-white/20 transition-colors">
// //                 <ArrowLeft size={20} />
// //               </button>
// //               <div>
// //                 <p className="text-slate-400 text-xs font-medium uppercase tracking-widest">Statistics</p>
// //                 <h1 className="text-2xl font-bold">Electricity Usage</h1>
// //               </div>
// //             </div>

// //             <div className="flex bg-white/5 p-1 rounded-xl border border-white/10">
// //               {['Today', 'Week', 'Month', 'Year', 'Quarter'].map((t) => (
// //                 <button key={t} className={`px-4 py-1.5 rounded-lg text-sm font-bold transition-all ${t === 'Week' ? 'bg-[#facc15] text-slate-900 shadow-lg' : 'text-slate-400 hover:text-white'}`}>
// //                   {t}
// //                 </button>
// //               ))}
// //             </div>
// //           </div>

// //           {/* Chart & Summary Cards */}
// //           <div className="grid grid-cols-1 lg:grid-cols-4 gap-8">
// //             {/* Main Chart */}
// //             <div className="lg:col-span-3 h-[350px] relative">
// //               <ResponsiveContainer width="100%" height="100%">
// //                 <AreaChart data={data}>
// //                   <defs>
// //                     <linearGradient id="chartGradient" x1="0" y1="0" x2="0" y2="1">
// //                       <stop offset="5%" stopColor="#3b82f6" stopOpacity={0.3}/>
// //                       <stop offset="95%" stopColor="#3b82f6" stopOpacity={0}/>
// //                     </linearGradient>
// //                   </defs>
// //                   <CartesianGrid strokeDasharray="0" vertical={false} stroke="rgba(255,255,255,0.05)" />
// //                   <XAxis
// //                     dataKey="day"
// //                     axisLine={false}
// //                     tickLine={false}
// //                     tick={{fill: 'rgba(255,255,255,0.4)', fontSize: 14, fontWeight: 500}}
// //                     dy={20}
// //                   />
// //                   <YAxis
// //                     axisLine={false}
// //                     tickLine={false}
// //                     tick={{fill: 'rgba(255,255,255,0.4)', fontSize: 12}}
// //                     tickFormatter={(value) => `${value} kW`}
// //                   />
// //                   <Tooltip
// //                     cursor={{ stroke: '#3b82f6', strokeWidth: 2 }}
// //                     content={({ active, payload }) => {
// //                       if (active && payload && payload.length) {
// //                         return (
// //                           <div className="bg-white text-slate-900 px-4 py-2 rounded-xl font-bold shadow-xl border-none">
// //                             {payload[0].value} kW
// //                           </div>
// //                         );
// //                       }
// //                       return null;
// //                     }}
// //                   />
// //                   <Area
// //                     type="monotone"
// //                     dataKey="usage"
// //                     stroke="#3b82f6"
// //                     strokeWidth={4}
// //                     fill="url(#chartGradient)"
// //                     dot={{ fill: '#3b82f6', strokeWidth: 2, r: 6, stroke: '#fff' }}
// //                     activeDot={{ r: 8, strokeWidth: 0 }}
// //                   />
// //                 </AreaChart>
// //               </ResponsiveContainer>
// //             </div>

// //             {/* Side Statistics Cards */}
// //             <div className="flex flex-col gap-4">
// //               <div className="bg-white/5 border border-white/10 p-6 rounded-[2rem] flex flex-col justify-between h-full">
// //                 <div>
// //                   <p className="text-slate-400 text-sm font-medium">This Week</p>
// //                   <h3 className="text-3xl font-bold mt-1">50 <span className="text-sm font-normal text-slate-500">kW</span></h3>
// //                 </div>
// //                 <div className="flex items-center gap-1 text-emerald-400 text-sm font-bold mt-4">
// //                   <TrendingUp size={16} /> +7.45%
// //                 </div>
// //               </div>

// //               <div className="bg-white/5 border border-white/10 p-6 rounded-[2rem] flex flex-col justify-between h-full">
// //                 <div>
// //                   <p className="text-slate-400 text-sm font-medium">Total Loss</p>
// //                   <h3 className="text-3xl font-bold mt-1">30.2 <span className="text-sm font-normal text-slate-500">kW</span></h3>
// //                 </div>
// //                 <div className="flex items-center gap-1 text-red-400 text-sm font-bold mt-4">
// //                   <TrendingDown size={16} /> -3.35%
// //                 </div>
// //               </div>
// //             </div>
// //           </div>
// //         </div>
// //       </div>

// //       {/* SECTION 2: ROOMS LIST */}
// //       <div className="max-w-6xl mx-auto w-full px-8 mt-12">
// //         <div className="flex items-center justify-between mb-6">
// //           <h2 className="text-xl font-bold text-slate-800 flex items-center gap-3">
// //             Your Rooms <span className="bg-slate-200 text-slate-600 px-2 py-0.5 rounded-md text-xs">4</span>
// //           </h2>
// //           <button className="text-blue-600 text-sm font-bold flex items-center gap-1">
// //             View all <ChevronRight size={16} />
// //           </button>
// //         </div>

// //         <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
// //           {roomsData.map((room, idx) => (
// //             <div key={idx} className="bg-white p-4 rounded-[2.5rem] border border-slate-100 shadow-sm hover:shadow-md transition-all group cursor-pointer">
// //               <div className="relative h-40 w-full overflow-hidden rounded-[2rem] mb-4">
// //                 <img src={room.img} alt={room.name} className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-500" />
// //                 <div className="absolute inset-0 bg-gradient-to-t from-black/20 to-transparent"></div>
// //               </div>
// //               <div className="flex justify-between items-end px-2 pb-2">
// //                 <div>
// //                   <h4 className="font-bold text-slate-800">{room.name}</h4>
// //                   <div className="flex items-center gap-2 mt-1">
// //                     <span className="w-2 h-2 rounded-full bg-blue-500"></span>
// //                     <span className="text-xs text-slate-400 font-medium">{room.devices} devices</span>
// //                   </div>
// //                 </div>
// //                 <div className="text-right">
// //                   <p className="text-xl font-black text-slate-800">{room.usage} <span className="text-xs font-normal text-slate-400">kW</span></p>
// //                 </div>
// //               </div>
// //             </div>
// //           ))}
// //         </div>
// //       </div>

// //     </div>
// //   );
// // };

// // export default Statistics;

import React, { useState, useEffect } from "react";
import {
  AreaChart,
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from "recharts";
import {
  ArrowLeft,
  TrendingUp,
  TrendingDown,
  ChevronRight,
  Zap,
  Activity,
} from "lucide-react";
import axios from "axios";
import { useDevices } from "../context/DeviceContext"; // Nhận trạng thái thực tế từ Context

const Statistics = () => {
  const { isOn } = useDevices();
  const [selectedRange, setSelectedRange] = useState("Week");
  const [totalKwh, setTotalKwh] = useState(0);
  const [chartData, setChartData] = useState([]);
  const [lossPercentage, setLossPercentage] = useState(0);

  const API_URL = "http://192.168.110.63:8080/telemetry"; // Khớp với IP server của bạn
  const ELECTRIC_PRICE = 3000; // VNĐ/kWh

  const roomsData = [
    {
      name: "Living Room",
      devices: 4,
      usage: 20,
      img: "https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?q=80&w=400",
    },
    {
      name: "Bedroom",
      devices: 4,
      usage: 20,
      img: "https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?q=80&w=400",
    },
    {
      name: "Bathroom",
      devices: 4,
      usage: 20,
      img: "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=400",
    },
  ];

  // Logic lấy và xử lý dữ liệu thời gian thực
  const fetchData = async () => {
    try {
      const rangeParam = selectedRange.toLowerCase().replace(" ", "_");
      const response = await axios.get(`${API_URL}?range=${rangeParam}`);
      const data = response.data;

      if (data && data.length > 0) {
        let currentWattSec = 0;
        let previousWattSec = 0;
        const espInterval = 2; // Giây
        let rawWatts = [];

        const mid = Math.floor(data.length / 2);

        data.forEach((item, index) => {
          try {
            const payload = JSON.parse(item.payload);
            const watt = parseFloat(payload.watt || 0);
            rawWatts.push(watt);

            // Tính kWh theo công thức Flutter
            if (index < mid) currentWattSec += watt * espInterval;
            else previousWattSec += watt * espInterval;
          } catch (e) {
            console.error("Parse error", e);
          }
        });

        const computedKwh = currentWattSec / 3600000;
        setTotalKwh(computedKwh);

        if (previousWattSec > 0) {
          const change =
            ((currentWattSec - previousWattSec) / previousWattSec) * 100;
          setLossPercentage(change.toFixed(2));
        }

        // Tạo 7 điểm biểu đồ dựa trên dữ liệu thật
        const dayLabels = ["M", "T", "W", "T", "F", "S", "S"];
        const chunkSize = Math.ceil(rawWatts.length / 7);
        const newChartData = dayLabels.map((day, i) => {
          const subList = rawWatts.slice(i * chunkSize, (i + 1) * chunkSize);
          const avg =
            subList.length > 0
              ? subList.reduce((a, b) => a + b, 0) / subList.length
              : 0;

          // Chỉ hiện sóng lượn khi đèn đang bật
          return { day, usage: isOn ? parseFloat((avg / 1000).toFixed(2)) : 0 };
        });
        setChartData(newChartData);
      }
    } catch (error) {
      console.error("Update Error:", error);
    }
  };

  useEffect(() => {
    fetchData();
    const timer = setInterval(fetchData, 2000); // 2s cập nhật một lần giống Flutter
    return () => clearInterval(timer);
  }, [selectedRange, isOn]);

  return (
    <div className="flex flex-col h-full bg-[#F8FAFC] overflow-y-auto pb-6">
      {/* SECTION 1: DARK DASHBOARD - Siết chặt max-w-5xl */}
      <div className="bg-[#1e293b] relative overflow-hidden px-4 py-6 md:px-10 md:py-8 rounded-b-[3rem] shadow-2xl">
        <div className="max-w-5xl mx-auto relative z-10">
          {/* Header */}
          <div className="flex justify-between items-center mb-8">
            <div className="flex items-center gap-4">
              <button className="p-2 bg-white/10 rounded-xl text-white hover:bg-white/20 transition-all">
                <ArrowLeft size={18} />
              </button>
              <div>
                <p className="text-slate-400 text-[10px] font-bold uppercase tracking-wider italic">
                  Real-time Analytics
                </p>
                <h1 className="text-lg font-bold text-white uppercase italic tracking-tight">
                  Electricity Usage
                </h1>
              </div>
            </div>

            <div className="flex bg-black/30 p-1 rounded-xl border border-white/5 backdrop-blur-sm">
              {["Today", "Week", "Month", "Year", "Quarter"].map((t) => (
                <button
                  key={t}
                  onClick={() => setSelectedRange(t)}
                  className={`px-4 py-1.5 rounded-lg text-[11px] font-bold transition-all ${
                    selectedRange === t
                      ? "bg-[#facc15] text-slate-900 shadow-md scale-105"
                      : "text-slate-400"
                  }`}
                >
                  {t}
                </button>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
            {/* Biểu đồ lượn sóng */}
            <div
              className={`lg:col-span-9 h-[280px] transition-all duration-1000 ${
                isOn ? "opacity-100" : "opacity-20"
              }`}
            >
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={chartData}>
                  <defs>
                    <linearGradient
                      id="chartGradient"
                      x1="0"
                      y1="0"
                      x2="0"
                      y2="1"
                    >
                      <stop offset="5%" stopColor="#3b82f6" stopOpacity={0.3} />
                      <stop offset="95%" stopColor="#3b82f6" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid
                    strokeDasharray="0"
                    vertical={false}
                    stroke="rgba(255,255,255,0.05)"
                  />
                  <XAxis
                    dataKey="day"
                    axisLine={false}
                    tickLine={false}
                    tick={{
                      fill: "rgba(255,255,255,0.3)",
                      fontSize: 13,
                      fontWeight: 600,
                    }}
                    dy={15}
                  />
                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "rgba(255,255,255,0.3)", fontSize: 11 }}
                    tickFormatter={(v) => `${v}kW`}
                  />
                  <Tooltip
                    content={({ active, payload }) =>
                      active &&
                      payload && (
                        <div className="bg-white text-slate-900 px-3 py-1 rounded-xl font-black shadow-xl text-xs border border-slate-100">
                          {payload[0].value} kW
                        </div>
                      )
                    }
                  />
                  <Area
                    type="monotone"
                    dataKey="usage"
                    stroke="#3b82f6"
                    strokeWidth={4}
                    fill="url(#chartGradient)"
                    dot={{
                      fill: "#3b82f6",
                      r: 4,
                      stroke: "#1e293b",
                      strokeWidth: 2,
                    }}
                  />
                </AreaChart>
              </ResponsiveContainer>
              {!isOn && (
                <div className="absolute inset-0 flex items-center justify-center text-slate-500 font-bold italic tracking-widest opacity-80">
                  DEVICE IS OFF
                </div>
              )}
            </div>

            {/* Thẻ chỉ số năng lượng */}
            <div className="lg:col-span-3 flex flex-col gap-4">
              <div className="bg-white/5 border border-white/10 p-5 rounded-[2rem] flex flex-col justify-between h-32 backdrop-blur-md">
                <div>
                  <p className="text-slate-400 text-[10px] font-bold uppercase tracking-widest italic opacity-80">
                    {selectedRange} Usage
                  </p>
                  <h3 className="text-3xl font-black text-white mt-1 leading-none italic tracking-tighter">
                    {isOn ? totalKwh.toFixed(3) : "0.000"}{" "}
                    <span className="text-sm font-normal text-slate-500 uppercase">
                      kWh
                    </span>
                  </h3>
                </div>
                <div className="flex items-center gap-1 text-[#4ade80] text-[11px] font-bold italic">
                  {new Intl.NumberFormat("vi-VN").format(
                    totalKwh * ELECTRIC_PRICE
                  )}{" "}
                  VNĐ
                </div>
              </div>

              <div className="bg-white/5 border border-white/10 p-5 rounded-[2rem] flex flex-col justify-between h-32 backdrop-blur-md">
                <div>
                  <p className="text-slate-400 text-[10px] font-bold uppercase tracking-widest italic opacity-80">
                    Total Loss
                  </p>
                  <h3 className="text-3xl font-black text-white mt-1 leading-none italic tracking-tighter">
                    {isOn ? (totalKwh * 0.15).toFixed(2) : "0.00"}{" "}
                    <span className="text-sm font-normal text-slate-500 uppercase">
                      kW
                    </span>
                  </h3>
                </div>
                <div
                  className={`flex items-center gap-1 text-[11px] font-bold mt-1 ${
                    lossPercentage >= 0 ? "text-[#f87171]" : "text-[#4ade80]"
                  }`}
                >
                  {lossPercentage >= 0 ? (
                    <TrendingUp size={14} />
                  ) : (
                    <TrendingDown size={14} />
                  )}{" "}
                  {Math.abs(lossPercentage)}%
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* SECTION 2: YOUR ROOMS - Giới hạn max-w-5xl */}
      <div className="max-w-5xl mx-auto w-full px-6 mt-8">
        <div className="flex items-center justify-between mb-6">
          <div className="flex items-center gap-3">
            <h2 className="text-lg font-black text-slate-800 tracking-tight italic uppercase">
              Your Rooms
            </h2>
            <span className="bg-slate-200 text-slate-600 px-2 py-0.5 rounded-lg text-xs font-bold">
              4
            </span>
          </div>
          <button className="text-slate-400 font-bold text-xs uppercase flex items-center gap-1 hover:text-blue-500">
            View all <ChevronRight size={14} />
          </button>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {roomsData.map((room, index) => (
            <div
              key={index}
              className="bg-white p-4 rounded-[2.5rem] border border-slate-100 shadow-sm hover:shadow-xl transition-all group"
            >
              <div className="relative h-32 w-full overflow-hidden rounded-[2rem] mb-4">
                <img
                  src={room.img}
                  className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                  alt={room.name}
                />
              </div>
              <div className="flex justify-between items-center px-2">
                <div>
                  <h4 className="font-bold text-sm text-slate-800 leading-none">
                    {room.name}
                  </h4>
                  <div className="flex items-center gap-1.5 mt-2 italic">
                    <div className="w-1.5 h-1.5 rounded-full bg-blue-500 animate-pulse"></div>
                    <span className="text-[10px] text-slate-400 font-bold">
                      4 devices
                    </span>
                  </div>
                </div>
                <div className="text-right italic">
                  <p className="text-xl font-black text-slate-900 tracking-tighter leading-none">
                    {room.usage}
                  </p>
                  <span className="text-[9px] font-black text-slate-400 uppercase">
                    kW
                  </span>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

export default Statistics;
