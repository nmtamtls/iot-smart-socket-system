import React, { createContext, useState, useContext, useEffect } from 'react';
import socketService from '../services/socketService';

const DeviceContext = createContext();

export const DeviceProvider = ({ children }) => {
    const [isOn, setIsOn] = useState(false);

    useEffect(() => {
        socketService.connect("ws://10.74.96.136:8080/iot-ws");
        const unsubscribe = socketService.subscribe((data) => {
            const msg = String(data);
            if (msg === "1" || msg.includes('"relay":true')) setIsOn(true);
            else if (msg === "0" || msg.includes('"relay":false')) setIsOn(false);
        });
        return () => unsubscribe();
    }, []);

    const toggleLamp = () => {
        const nextState = !isOn;
        setIsOn(nextState);
        socketService.send(nextState ? "1" : "0");
    };

    return (
        <DeviceContext.Provider value={{ isOn, toggleLamp }}>
            {children}
        </DeviceContext.Provider>
    );
};

export const useDevices = () => useContext(DeviceContext);