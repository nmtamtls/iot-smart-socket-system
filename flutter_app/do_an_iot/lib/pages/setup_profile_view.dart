import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:do_an_iot/pages/success_view.dart';

class SetupProfileView extends StatefulWidget {
  const SetupProfileView({super.key});

  @override
  State<SetupProfileView> createState() => _SetupProfileViewState();
}

class _SetupProfileViewState extends State<SetupProfileView> {
  final TextEditingController _countrySearchController =
      TextEditingController();
  int _currentStep = 1;
  final int _totalSteps = 4;

  // Dữ liệu Quốc gia linh động
  String _selectedCountry = "Vietnam";
  String _searchQuery = "";

  final List<Map<String, String>> _allCountries = [
    {"name": "Afghanistan", "flag": "🇦🇫"},
    {"name": "Albania", "flag": "🇦🇱"},
    {"name": "Algeria", "flag": "🇩🇿"},
    {"name": "Andorra", "flag": "🇦🇩"},
    {"name": "Angola", "flag": "🇦🇴"},
    {"name": "Argentina", "flag": "🇦🇷"},
    {"name": "Australia", "flag": "🇦🇺"},
    {"name": "Brazil", "flag": "🇧🇷"},
    {"name": "Canada", "flag": "🇨🇦"},
    {"name": "China", "flag": "🇨🇳"},
    {"name": "France", "flag": "🇫🇷"},
    {"name": "Germany", "flag": "🇩🇪"},
    {"name": "Japan", "flag": "🇯🇵"},
    {"name": "South Korea", "flag": "🇰🇷"},
    {"name": "United Arab Emirates", "flag": "🇦🇪"},
    {"name": "United Kingdom", "flag": "🇬🇧"},
    {"name": "United States of America", "flag": "🇺🇸"},
    {"name": "Vietnam", "flag": "🇻🇳"},
  ];

  final TextEditingController _homeNameController = TextEditingController(
    text: "My Home",
  );

  final List<Map<String, dynamic>> _rooms = [
    {"name": "Living Room", "image": "assets/LivingRoom.png", "selected": true},
    {"name": "Bedroom", "image": "assets/BedRoom.png", "selected": true},
    {"name": "Bathroom", "image": "assets/BathRoom.png", "selected": true},
    {"name": "Kitchen", "image": "assets/Kitchen.png", "selected": true},
    {"name": "Study Room", "image": "assets/StudyRoom.png", "selected": false},
    {"name": "Dining Room", "image": "assets/DiningRoom.png", "selected": true},
    {"name": "Backyard", "image": "assets/Backyard.png", "selected": true},
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (_currentStep > 1) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _currentStep / _totalSteps,
            backgroundColor: Colors.grey[200],
            color: const Color(0xFF3D5AFE),
            minHeight: 8,
          ),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                "$_currentStep / $_totalSteps",
                style: GoogleFonts.poppins(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildCurrentStepUI()),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStepUI() {
    switch (_currentStep) {
      case 1:
        return _buildSelectCountry();
      case 2:
        return _buildAddHomeName();
      case 3:
        return _buildAddRooms();
      case 4:
        return _buildSetLocation();
      default:
        return const SizedBox();
    }
  }

  // --- BƯỚC 1: QUỐC GIA ---
  // 2. Cập nhật Widget _buildSelectCountry
  Widget _buildSelectCountry() {
    final filteredCountries = _allCountries
        .where(
          (c) => c['name']!.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildStepHeader(
            "Select ",
            "Country",
            " of Origin",
            "Let's start by selecting the country where your smart haven resides.",
          ),
          const SizedBox(height: 30),

          // TextField tìm kiếm
          TextField(
            controller: _countrySearchController, // Thêm controller vào đây
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: "Search Country...",
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              // Nút xóa nhanh nội dung tìm kiếm
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _countrySearchController.clear();
                        setState(() => _searchQuery = "");
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF8F9FB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: ListView.builder(
              itemCount: filteredCountries.length,
              itemBuilder: (context, index) {
                final country = filteredCountries[index];
                final isSelected = _selectedCountry == country['name'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCountry = country['name']!;
                      // KHI BẤM CHỌN: Hiển thị tên quốc gia lên thanh tìm kiếm
                      _countrySearchController.text = _selectedCountry;
                      _searchQuery = _selectedCountry;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF3D5AFE).withOpacity(0.05)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF3D5AFE)
                            : Colors.grey.shade100,
                        width: 2,
                      ),
                    ),
                    child: ListTile(
                      leading: Text(
                        country['flag']!,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        country['name']!,
                        style: GoogleFonts.poppins(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF3D5AFE)
                              : Colors.black,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFF3D5AFE),
                            )
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- BƯỚC 2: TÊN NHÀ ---
  Widget _buildAddHomeName() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          _buildStepHeader(
            "Add ",
            "Home",
            " Name",
            "Every smart home needs a name. What would you like to call yours?",
          ),
          const SizedBox(height: 40),
          TextField(
            controller: _homeNameController,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF8F9FB),
              contentPadding: const EdgeInsets.all(20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- BƯỚC 3: PHÒNG ---
  Widget _buildAddRooms() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          _buildStepHeader(
            "Add ",
            "Rooms",
            "",
            "Select the rooms in your house. Don't worry, you can always add more later.",
          ),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.0,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
            ),
            itemCount: _rooms.length + 1,
            itemBuilder: (context, index) {
              if (index == _rooms.length) return _buildAddRoomCard();
              return _roomCard(_rooms[index]);
            },
          ),
        ],
      ),
    );
  }

  // --- BƯỚC 4: VỊ TRÍ ---
  Widget _buildSetLocation() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            "Set Home ",
            "Location",
            "",
            "Pin your home's location to enhance location-based features. Privacy is our priority.",
          ),
          const SizedBox(height: 30),
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              image: const DecorationImage(
                image: AssetImage('assets/map_sample.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.location_on,
                color: Color(0xFF3D5AFE),
                size: 50,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Address Details",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            readOnly: true,
            decoration: InputDecoration(
              hintText: "701 7th Ave, New York, 10036, USA",
              filled: true,
              fillColor: const Color(0xFFF8F9FB),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF3D5AFE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Enable Location",
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Please activate the location feature, so we can find your home address.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3D5AFE),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "Enable Location",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Not Now",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- CÁC WIDGET HỖ TRỢ ---

  Widget _buildStepHeader(String p1, String p2, String p3, String sub) {
    return Column(
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            children: [
              TextSpan(text: p1),
              TextSpan(
                text: p2,
                style: const TextStyle(color: Color(0xFF3D5AFE)),
              ),
              TextSpan(text: p3),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          sub,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.grey,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _roomCard(Map<String, dynamic> room) {
    bool isSelected = room['selected'];
    return GestureDetector(
      onTap: () => setState(() => room['selected'] = !isSelected),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF3D5AFE).withOpacity(0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF3D5AFE) : Colors.grey.shade100,
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Thay đổi từ Icon sang Image.asset
                  Image.asset(
                    room['image'],
                    width: 28, // Điều chỉnh kích thước ảnh cho phù hợp
                    height: 28,
                    // Nếu ảnh là dạng icon đơn sắc, bạn có thể dùng color để đổi màu
                    color: isSelected ? const Color(0xFF3D5AFE) : Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    room['name'],
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF3D5AFE)
                          : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Positioned(
                top: 10,
                right: 10,
                child: Icon(
                  Icons.check_circle,
                  size: 18,
                  color: Color(0xFF3D5AFE),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddRoomCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_circle_outline, color: Colors.grey),
          SizedBox(height: 4),
          Text("Add Room", style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  // --- CHỈNH SỬA TẠI ĐÂY: CHIA ĐỀU NÚT BẤM ---
  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        children: [
          // Nút Skip
          Expanded(
            flex: 1, // Chia tỉ lệ 1
            child: ElevatedButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SuccessView()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F3FF),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                "Skip",
                style: GoogleFonts.poppins(
                  color: const Color(0xFF3D5AFE),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          // Nút Continue / Finish
          Expanded(
            flex: 1, // Chia tỉ lệ 1 (bằng với Skip)
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep < _totalSteps) {
                  setState(() => _currentStep++);
                  if (_currentStep == 4) {
                    Future.delayed(
                      const Duration(milliseconds: 300),
                      _showLocationDialog,
                    );
                  }
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SuccessView(),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3D5AFE),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                _currentStep == _totalSteps ? "Finish" : "Continue",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
