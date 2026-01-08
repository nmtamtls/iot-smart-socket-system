import React, { useState, useEffect, useRef } from "react";
import { Sun, Moon, Coffee, Briefcase, Zap, Loader2 } from "lucide-react";
import lampImg from "../../assets/lamp.png";
import { useDevices } from "../../context/DeviceContext"; // Thêm import

const LampDetail = () => {
  const [brightness, setBrightness] = useState(80);
  const [temp, setTemp] = useState(45);
  const [isChanging, setIsChanging] = useState(false);
  
  // Lấy trạng thái và hàm điều khiển từ Context thay vì dùng useState nội bộ
  const { isOn, toggleLamp } = useDevices();

  return (
    <div className="grid grid-cols-12 gap-8 animate-in fade-in zoom-in duration-700 p-4">
      
      {/* CỘT TRÁI: HIỂN THỊ ĐÈN & CÔNG TẮC */}
      <div className="col-span-12 lg:col-span-5 space-y-8">
        <div className="relative flex items-center justify-center py-10 min-h-[350px]">
          <div className={`absolute w-64 h-64 rounded-full blur-[100px] transition-all duration-700 ${isOn ? 'bg-yellow-200 opacity-60' : 'bg-slate-200 opacity-10'}`}></div>
          
          <img 
            src={lampImg} 
            className={`w-64 relative z-10 transition-all duration-500 ${!isOn && 'grayscale opacity-40 hover:opacity-50'}`} 
            style={{ 
                filter: isOn 
                    ? `brightness(${0.6 + brightness/100}) drop-shadow(0 0 30px rgba(253, 224, 71, 0.3))` 
                    : 'brightness(0.3)' 
            }}
            alt="Smart Lamp" 
          />
        </div>

        {/* Card điều khiển Power & Độ sáng */}
        <div className="bg-white p-8 rounded-[2.5rem] shadow-sm border border-slate-50 space-y-8">
          <div className="flex justify-between items-center pb-6 border-b border-slate-100">
            <span className="font-bold text-slate-400 text-xs uppercase tracking-widest">Power Control</span>
            <div className="flex items-center gap-3">
              {isChanging && <Loader2 size={16} className="animate-spin text-yellow-500" />}
              <span className={`font-black transition-colors ${isOn ? 'text-yellow-500' : 'text-slate-300'}`}>
                {isOn ? 'ON' : 'OFF'}
              </span>
              <button
                type="button"
                onClick={toggleLamp} // Gọi hàm từ context
                className={`w-14 h-7 rounded-full p-1 flex items-center transition-all duration-500 shadow-inner ${isOn ? 'bg-yellow-400' : 'bg-slate-200'}`}
              >
                <div className={`w-5 h-5 bg-white rounded-full shadow-md transform transition-transform duration-300 ${isOn ? 'translate-x-7' : 'translate-x-0'}`}></div>
              </button>
            </div>
          </div>

          <div className={`space-y-4 pt-2 transition-all duration-500 ${!isOn && 'opacity-30 pointer-events-none grayscale'}`}>
            <div className="flex justify-between uppercase text-[10px] font-black text-slate-400 tracking-tighter">
              <span>Intensity</span>
              <span className="text-slate-900">{brightness}%</span>
            </div>
            <div className="h-10 bg-slate-50 rounded-2xl relative overflow-hidden flex items-center px-1 border border-slate-100 shadow-inner">
              <input 
                type="range" 
                className="absolute inset-0 w-full h-full opacity-0 cursor-pointer z-20"
                min="10"
                max="100"
                value={brightness} 
                onChange={(e) => setBrightness(e.target.value)}
              />
              <div 
                className="h-8 bg-gradient-to-r from-yellow-300 to-yellow-500 rounded-xl shadow-sm transition-all duration-200" 
                style={{ width: `${brightness}%` }}
              ></div>
            </div>
          </div>
        </div>
      </div>

      {/* CỘT PHẢI: CHI TIẾT NHIỆT ĐỘ MÀU & CHẾ ĐỘ */}
      <div className={`col-span-12 lg:col-span-7 space-y-8 transition-all duration-700 ${!isOn && 'blur-sm opacity-50 pointer-events-none'}`}>
        <div className="bg-white p-12 rounded-[3rem] shadow-sm flex flex-col items-center justify-center relative min-h-[500px] border border-slate-50">
          <h3 className="absolute top-10 left-10 font-black text-xl text-slate-800 tracking-tight">Color Temperature</h3>
          <div className="w-72 h-72 rounded-full border-[18px] border-slate-50 flex flex-col items-center justify-center relative shadow-inner">
              <div className="text-center">
                <span className="text-5xl font-black text-slate-800 tracking-tighter">4500</span>
                <span className="text-xl font-black text-slate-800 ml-1">K</span>
                <p className="text-[10px] font-bold text-slate-400 uppercase mt-2 tracking-widest">Natural White</p>
              </div>
              <div 
                className="absolute w-8 h-8 bg-white rounded-full border-4 border-yellow-400 shadow-xl z-20"
                style={{ 
                    transform: `rotate(${temp * 3.6}deg) translateY(-144px)`, 
                    transition: 'transform 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275)' 
                }}
              ></div>
              <div className="absolute inset-0 rounded-full border-[18px] border-transparent border-t-orange-200 border-r-yellow-100 border-b-blue-50 border-l-blue-100 opacity-40"></div>
          </div>

          <div className="grid grid-cols-4 gap-6 mt-16 w-full px-6">
              <ModeButton icon={<Coffee />} label="Relax" active={true} color="bg-orange-400" />
              <ModeButton icon={<Briefcase />} label="Work" color="bg-blue-500" />
              <ModeButton icon={<Moon />} label="Night" color="bg-indigo-600" />
              <ModeButton icon={<Zap />} label="Reading" color="bg-yellow-500" />
          </div>
        </div>
      </div>
    </div>
  );
};

const ModeButton = ({ icon, label, active = false, color }) => (
  <div className="flex flex-col items-center gap-3 group cursor-pointer">
    <div className={`w-16 h-16 rounded-[1.5rem] flex items-center justify-center transition-all duration-300 ${
        active 
        ? `${color} text-white shadow-lg scale-110` 
        : 'bg-white border border-slate-100 text-slate-300 hover:border-slate-300 hover:text-slate-500'
    }`}>
      {React.cloneElement(icon, { size: 24 })}
    </div>
    <span className={`text-[10px] font-black uppercase tracking-tight ${active ? 'text-slate-800' : 'text-slate-400'}`}>
        {label}
    </span>
  </div>
);

export default LampDetail;

// import React, { useState, useEffect, useCallback, useRef } from "react";
// import { Sun, Moon, Coffee, Briefcase, Zap, Loader2 } from "lucide-react";
// import lampImg from "../../assets/lamp.png";
// import socketService from "../../services/socketService";

// const LampDetail = () => {
//   const [brightness, setBrightness] = useState(80);
//   const [temp, setTemp] = useState(45);
//   const [isOn, setIsOn] = useState(false);
//   const [isChanging, setIsChanging] = useState(false);
  
//   // useRef giúp kiểm soát việc cập nhật trạng thái khi đang tương tác
//   const isOperating = useRef(false);

//   useEffect(() => {
//     // 1. KẾT NỐI WEBSOCKET (Sử dụng IP Server của bạn)
//     socketService.connect("ws://192.168.1.199:8080/iot-ws");

//     // 2. ĐĂNG KÝ NHẬN DỮ LIỆU ĐỒNG BỘ
//     const unsubscribe = socketService.subscribe((data) => {
//       // Nếu chính người dùng đang bấm nút, bỏ qua dữ liệu phản hồi trong 500ms đầu để tránh nhảy giao diện
//       if (isOperating.current) return;

//       const msg = String(data);
//       console.log("Dữ liệu đồng bộ từ Server:", msg);

//       // Phân tích dữ liệu (Chuỗi "1"/"0" hoặc JSON từ ESP32)
//       if (msg === "1" || msg.includes('"relay":1') || msg.includes('"relay":true')) {
//         setIsOn(true);
//       } else if (msg === "0" || msg.includes('"relay":0') || msg.includes('"relay":false')) {
//         setIsOn(false);
//       }
//       setIsChanging(false);
//     });

//     return () => unsubscribe();
//   }, []);

//   // 3. HÀM ĐIỀU KHIỂN TỨC THÌ (WEBSOCKET)
//   const togglePower = (e) => {
//     e.preventDefault();
//     if (isChanging) return;

//     setIsChanging(true);
//     isOperating.current = true; // Khóa cập nhật từ socket trong chốc lát
    
//     const nextState = !isOn;
    
//     // Gửi lệnh qua WebSocket (Tốc độ cao hơn Axios nhiều lần)
//     socketService.send(nextState ? "1" : "0");
    
//     // Optimistic Update: Cập nhật UI ngay lập tức để người dùng thấy mượt
//     setIsOn(nextState);

//     // Giải phóng khóa sau 500ms để bắt đầu nhận dữ liệu đồng bộ mới
//     setTimeout(() => {
//       setIsChanging(false);
//       isOperating.current = false;
//     }, 500);
//   };

//   return (
//     <div className="grid grid-cols-12 gap-8 animate-in fade-in zoom-in duration-700 p-4">
      
//       {/* CỘT TRÁI: ĐÈN & ĐIỀU KHIỂN CƠ BẢN */}
//       <div className="col-span-12 lg:col-span-5 space-y-8">
//         <div className="relative flex items-center justify-center py-10 min-h-[350px]">
//           <div className={`absolute w-64 h-64 rounded-full blur-[100px] transition-all duration-500 ${isOn ? 'bg-yellow-200 opacity-50' : 'bg-slate-200 opacity-10'}`}></div>
//           <img 
//             src={lampImg} 
//             className={`w-64 relative z-10 transition-all duration-500 ${!isOn && 'grayscale opacity-40'}`} 
//             style={{ filter: isOn ? `brightness(${0.5 + brightness/100})` : 'brightness(0.3)' }}
//             alt="Smart Lamp" 
//           />
//         </div>

//         <div className="bg-white p-8 rounded-[2.5rem] shadow-sm border border-slate-50 space-y-8">
//           <div className="flex justify-between items-center pb-6 border-b">
//             <span className="font-bold text-slate-400 text-xs uppercase tracking-widest">Power</span>
//             <div className="flex items-center gap-3">
//               {isChanging && <Loader2 size={16} className="animate-spin text-yellow-500" />}
//               <span className={`font-black ${isOn ? 'text-yellow-500' : 'text-slate-300'}`}>{isOn ? 'ON' : 'OFF'}</span>
//               <button
//                 type="button"
//                 onClick={togglePower}
//                 className={`w-12 h-6 rounded-full p-1 flex items-center transition-all duration-300 ${isOn ? 'bg-yellow-400' : 'bg-slate-200'}`}
//               >
//                 <div className={`w-4 h-4 bg-white rounded-full shadow transform transition-all duration-300 ${isOn ? 'translate-x-6' : 'translate-x-0'}`}></div>
//               </button>
//             </div>
//           </div>

//           {/* Slider độ sáng */}
//           <div className={`space-y-4 pt-2 transition-all duration-500 ${!isOn && 'opacity-30 pointer-events-none'}`}>
//             <div className="flex justify-between uppercase text-xs font-bold text-slate-400">
//               <span>Brightness</span>
//               <span>{brightness}%</span>
//             </div>
//             <div className="h-10 bg-slate-50 rounded-2xl relative overflow-hidden flex items-center px-1 border border-slate-100/50 shadow-inner">
//               <input 
//                 type="range" className="absolute inset-0 w-full h-full opacity-0 cursor-pointer z-20"
//                 value={brightness} onChange={(e) => setBrightness(e.target.value)}
//               />
//               <div className="h-8 bg-gradient-to-r from-yellow-300 to-yellow-500 rounded-xl shadow-lg transition-all" style={{ width: `${brightness}%` }}></div>
//             </div>
//           </div>
//         </div>
//       </div>

//       {/* CỘT PHẢI: CHI TIẾT MÀU SẮC (GIỮ NGUYÊN GIAO DIỆN ĐẸP) */}
//       <div className={`col-span-12 lg:col-span-7 space-y-8 transition-all duration-500 ${!isOn && 'blur-md opacity-50 pointer-events-none'}`}>
//         <div className="bg-white p-12 rounded-[3rem] shadow-sm flex flex-col items-center justify-center relative min-h-[500px]">
//           <h3 className="absolute top-10 left-10 font-black text-xl text-slate-800 tracking-tight">Color Temperature</h3>
//           <div className="w-72 h-72 rounded-full border-[18px] border-slate-50 flex flex-col items-center justify-center relative">
//               <div className="text-center">
//                 <span className="text-5xl font-black text-slate-800 tracking-tighter">4500</span>
//                 <span className="text-xl font-black text-slate-800 ml-1">K</span>
//                 <p className="text-[10px] font-bold text-slate-400 uppercase mt-2 tracking-widest">Natural White</p>
//               </div>
//               <div 
//                 className="absolute w-8 h-8 bg-white rounded-full border-4 border-yellow-400 shadow-lg z-20"
//                 style={{ transform: `rotate(${temp * 3.6}deg) translateY(-144px)`, transition: 'transform 0.3s ease-out' }}
//               ></div>
//               <div className="absolute inset-0 rounded-full border-[18px] border-transparent border-t-orange-200 border-r-yellow-100 border-b-blue-50 border-l-blue-200 opacity-40"></div>
//           </div>

//           <div className="grid grid-cols-4 gap-6 mt-16 w-full px-6">
//              <ModeButton icon={<Coffee />} label="Relax" active={true} color="bg-orange-400" />
//              <ModeButton icon={<Briefcase />} label="Work" color="bg-blue-500" />
//              <ModeButton icon={<Moon />} label="Night" color="bg-indigo-600" />
//              <ModeButton icon={<Zap />} label="Reading" color="bg-yellow-500" />
//           </div>
//         </div>
//       </div>
//     </div>
//   );
// };

// const ModeButton = ({ icon, label, active = false, color }) => (
//   <div className="flex flex-col items-center gap-3 group cursor-pointer">
//     <div className={`w-16 h-16 rounded-[1.5rem] flex items-center justify-center transition-all ${active ? `${color} text-white shadow-xl scale-105` : 'bg-white border border-slate-100 text-slate-300 hover:bg-slate-50'}`}>
//       {React.cloneElement(icon, { size: 24 })}
//     </div>
//     <span className={`text-[11px] font-black uppercase tracking-tighter ${active ? 'text-slate-800' : 'text-slate-400 font-bold'}`}>{label}</span>
//   </div>
// );

// export default LampDetail;