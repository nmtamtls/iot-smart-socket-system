import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/relay_service.dart';

class RelayPage extends StatefulWidget {
  final String deviceName;
  final bool initialIsOn;

  const RelayPage({
    super.key,
    this.deviceName = "Smart V1 CCTV",
    this.initialIsOn = true,
  });

  @override
  State<RelayPage> createState() => _RelayPageState();
}

class _RelayPageState extends State<RelayPage> {
  late bool isOn;
  double brightness = 0.85;
  double saturation = 0.64;
  String activeTab = "Color";
  Timer? debounce;

  @override
  void initState() {
    super.initState();
    isOn = widget.initialIsOn;
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  void _sendUpdate(String command, dynamic value) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 200), () {
      RelayService.sendPayload("$command:$value");
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, isOn);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context, isOn),
          ),
          title: Text(
            "Control Device",
            style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
        ),
        // Sử dụng SafeArea để tránh bị lẹm vào phần notch/tai thỏ
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              // MainAxisSize.max giúp Column chiếm hết chiều cao màn hình
              mainAxisSize: MainAxisSize.max,
              children: [
                const SizedBox(height: 10),
                _buildHeader(),
                
                const SizedBox(height: 25),
                _buildTabSelector(),
                
                // Expanded bao quanh ColorWheel giúp nó tự co giãn 
                // theo không gian trống còn lại mà không gây tràn (overflow)
                Expanded(
                  child: Center(
                    child: _buildColorWheel(),
                  ),
                ),
                
                _buildSliders(),
                
                const SizedBox(height: 30),
                _buildBottomButton(),
                const SizedBox(height: 20), // Khoảng cách an toàn dưới cùng
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.grey.shade50, shape: BoxShape.circle),
          child: Icon(
            Icons.lightbulb_outline,
            color: isOn ? Colors.orange : Colors.grey,
            size: 30,
          ),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.deviceName, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Living Room", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
          ],
        ),
        const Spacer(),
        Switch(
          value: isOn,
          activeColor: const Color(0xFF3B5BDB),
          onChanged: (val) {
            setState(() => isOn = val);
            RelayService.sendPayload(isOn ? "1" : "0");
          },
        ),
      ],
    );
  }

  Widget _buildTabSelector() {
    final tabs = ["White", "Color", "Scene"];
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: const Color(0xFFF1F3F5), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: tabs.map((tab) {
          bool isActive = activeTab == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => activeTab = tab),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF3B5BDB) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: isActive ? Colors.white : Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildColorWheel() {
    // LayoutBuilder giúp vòng tròn màu tự thu nhỏ lại trên màn hình thấp
    return LayoutBuilder(
      builder: (context, constraints) {
        double size = constraints.maxHeight < 280 ? constraints.maxHeight : 280;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size, height: size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [Colors.red, Colors.yellow, Colors.green, Colors.cyan, Colors.blue, Colors.purple, Colors.red],
                ),
              ),
            ),
            Container(
              width: size * 0.7, height: size * 0.7,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(
                Icons.lightbulb,
                size: size * 0.3,
                color: isOn ? Colors.orange.withOpacity(0.3) : Colors.grey.shade100,
              ),
            ),
            Positioned(
              right: size * 0.15, top: size * 0.25,
              child: Container(
                width: 30, height: 30,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF3B5BDB), width: 4),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSliders() {
    return Column(
      children: [
        _buildSliderRow(
          icon: Icons.wb_sunny_outlined,
          value: brightness,
          label: "${(brightness * 100).toInt()}%",
          onChanged: (v) {
            setState(() => brightness = v);
            _sendUpdate("BRIGHT", (v * 100).round());
          },
        ),
        const SizedBox(height: 10),
        _buildSliderRow(
          icon: Icons.opacity,
          value: saturation,
          label: "${(saturation * 100).toInt()}%",
          onChanged: (v) {
            setState(() => saturation = v);
            _sendUpdate("SAT", (v * 100).round());
          },
        ),
      ],
    );
  }

  Widget _buildSliderRow({required IconData icon, required double value, required String label, required ValueChanged<double> onChanged}) {
    return Row(
      children: [
        Icon(icon, color: Colors.black54),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF3B5BDB),
              inactiveTrackColor: const Color(0xFFF1F3F5),
              thumbColor: Colors.white,
              trackHeight: 6,
            ),
            child: Slider(value: value, onChanged: isOn ? onChanged : null),
          ),
        ),
        SizedBox(
          width: 35,
          child: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEDF2FF),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: Text(
          "Schedule Automatic ON/OFF",
          style: GoogleFonts.poppins(color: const Color(0xFF3B5BDB), fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}