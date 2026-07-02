import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:pashudrishti/services/api_service.dart';
import 'package:pashudrishti/services/auth_service.dart';
import 'package:pashudrishti/services/user_service.dart';
import 'package:pashudrishti/services/ai_service.dart';

class UserProfile {
  String name;
  String email;
  String phone;
  String farmSize;
  int totalAnimals;
  String primaryAnimals;
  String experience;
  String status;
  String memberSince;

  UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.farmSize,
    required this.totalAnimals,
    required this.primaryAnimals,
    required this.experience,
    required this.status,
    required this.memberSince,
  });
}

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String phone;
  final String address;
  final LatLng location;
  final double rating;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    required this.address,
    required this.location,
    required this.rating,
  });
}

class LivestockCase {
  final String id;
  final String title;
  final String animalType;
  final DateTime date;
  String status; // "Pending", "Under Treatment", "Resolved"
  final List<String> symptoms;
  final String description;
  final String? doctorName;
  final String? imagePath;

  LivestockCase({
    required this.id,
    required this.title,
    required this.animalType,
    required this.date,
    required this.status,
    required this.symptoms,
    required this.description,
    this.doctorName,
    this.imagePath,
  });
}

class ChatMessage {
  final String sender; // "user" or "ai"
  final String text;
  final DateTime time;
  final String? imagePath;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.time,
    this.imagePath,
  });
}

class AppState extends ChangeNotifier {
  // Authentication State
  bool _isLoggedIn = false;
  String? _token;
  Map<String, dynamic>? _user;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Active navigation tab index
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // Dashboard Data
  int _totalCasesCount = 0;
  int _pendingCasesCount = 0;
  int _resolvedCasesCount = 0;

  int get totalCasesCount => _totalCasesCount;
  int get pendingCasesCount => _pendingCasesCount;
  int get resolvedCasesCount => _resolvedCasesCount;

  // Doctors list
  List<Doctor> _doctors = [];
  List<Doctor> get doctors => _doctors;

  // Cases List
  List<LivestockCase> _cases = [];
  List<LivestockCase> get cases => _cases;

  // Current user profile
  UserProfile? _profile;
  UserProfile? get profile => _profile;

  // AI Assistant chat history
  final List<ChatMessage> _chatHistory = [
    ChatMessage(
      sender: 'ai',
      text: 'Hello! I\'m your AI Livestock Health Assistant. Ask me anything about your animals\' health, or use the form below to run a symptom diagnosis.',
      time: DateTime.now().subtract(const Duration(minutes: 30)),
    )
  ];

  List<ChatMessage> get chatHistory => _chatHistory;

  void addChatMessage(ChatMessage msg) {
    _chatHistory.add(msg);
    notifyListeners();
  }

  // Symptom checkers selections
  String _selectedFever = 'Select';
  String _selectedAppetite = 'Select';
  String _selectedLesions = 'Select';

  String get selectedFever => _selectedFever;
  String get selectedAppetite => _selectedAppetite;
  String get selectedLesions => _selectedLesions;

  void setFever(String val) {
    _selectedFever = val;
    notifyListeners();
  }

  void setAppetite(String val) {
    _selectedAppetite = val;
    notifyListeners();
  }

  void setLesions(String val) {
    _selectedLesions = val;
    notifyListeners();
  }

  // Constructor
  AppState() {
    initFromStorage();
  }

  Future<void> initFromStorage() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loggedIn = await AuthService.isLoggedIn();
      if (loggedIn) {
        _token = await ApiService.getToken();
        _user = await AuthService.getCurrentUser();
        _isLoggedIn = true;
        
        // Fetch dashboard and other resources
        await loadDashboard();
        await loadCases();
        await loadDoctors();
        await loadProfile();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    final result = await AuthService.login(email, password);
    if (result['success']) {
      _isLoggedIn = true;
      _user = result['user'];
      _token = await ApiService.getToken();
      
      // Load data
      await loadDashboard();
      await loadCases();
      await loadDoctors();
      await loadProfile();
    } else {
      _errorMessage = result['error'];
    }
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await AuthService.logout();
    _isLoggedIn = false;
    _user = null;
    _token = null;
    _cases = [];
    _doctors = [];
    _profile = null;
    _totalCasesCount = 0;
    _pendingCasesCount = 0;
    _resolvedCasesCount = 0;
    notifyListeners();
  }
  
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    final result = await AuthService.register(
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
    );
    if (result['success']) {
      _isLoggedIn = true;
      _user = result['user'];
      _token = await ApiService.getToken();
      
      await loadDashboard();
      await loadCases();
      await loadDoctors();
      await loadProfile();
    } else {
      _errorMessage = result['error'];
    }
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> loadDashboard() async {
    final result = await UserService.getDashboard();
    if (result['success']) {
      final data = result['data'];
      _totalCasesCount = data['totalCases'] ?? 0;
      _pendingCasesCount = data['pendingCases'] ?? 0;
      _resolvedCasesCount = data['resolvedCases'] ?? 0;
      
      if (data['nearbyDoctors'] != null) {
        final List<dynamic> docsJson = data['nearbyDoctors'];
        _doctors = docsJson.map((d) => _mapDoctor(d)).toList();
      }
      notifyListeners();
    }
  }

  Future<void> loadCases() async {
    final result = await UserService.getMyCases();
    if (result['success']) {
      final List<dynamic> casesJson = result['cases'];
      _cases = casesJson.map((c) => _mapCase(c)).toList();
      notifyListeners();
    }
  }

  Future<void> loadDoctors() async {
    final result = await UserService.getNearbyDoctors();
    if (result['success']) {
      final List<dynamic> docsJson = result['doctors'];
      _doctors = docsJson.map((d) => _mapDoctor(d)).toList();
      notifyListeners();
    }
  }

  Future<void> loadProfile() async {
    final result = await UserService.getProfile();
    if (result['success']) {
      final p = result['profile'];
      
      String memberSince = 'June 2024';
      if (p['created_at'] != null) {
        try {
          final date = DateTime.parse(p['created_at']);
          final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
          memberSince = '${months[date.month - 1]} ${date.year}';
        } catch (_) {}
      }

      _profile = UserProfile(
        name: p['name'] ?? '',
        email: p['email'] ?? '',
        phone: p['phone'] ?? '',
        farmSize: '12 Acres',
        totalAnimals: _cases.length,
        primaryAnimals: 'Cows & Buffaloes',
        experience: '5 Years',
        status: p['status'] ?? 'Active',
        memberSince: memberSince,
      );
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String farmSize,
    required String primaryAnimals,
    required String experience,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await UserService.updateProfile(name, phone);
    if (result['success']) {
      await loadProfile();
      if (_profile != null) {
        _profile!.farmSize = farmSize;
        _profile!.primaryAnimals = primaryAnimals;
        _profile!.experience = experience;
      }
    } else {
      _errorMessage = result['error'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> submitNewCase({
    required String animalType,
    required String breed,
    required String age,
    required String weight,
    required String location,
    required String fever,
    required String appetite,
    required String lesions,
    required String notes,
    String? imageUrl,
    Map<String, dynamic>? aiAnalysis,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await UserService.submitCase(
      animalType: animalType,
      breed: breed,
      age: age,
      weight: weight,
      location: location,
      fever: fever,
      appetite: appetite,
      lesions: lesions,
      notes: notes,
      imageUrl: imageUrl,
      aiAnalysis: aiAnalysis,
    );

    if (result['success']) {
      await loadCases();
      await loadDashboard();
    } else {
      _errorMessage = result['error'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  void addCase(LivestockCase newCase) {
    _cases.insert(0, newCase);
    _totalCasesCount++;
    if (newCase.status == 'Pending') {
      _pendingCasesCount++;
    } else if (newCase.status == 'Resolved') {
      _resolvedCasesCount++;
    } else if (newCase.status == 'Under Treatment') {
      // If we need to track any other status, we can do it here
    }
    notifyListeners();
  }

  void updateCaseStatus(String caseId, String status) {
    try {
      final index = _cases.indexWhere((c) => c.id == caseId);
      if (index != -1) {
        final oldStatus = _cases[index].status;
        _cases[index].status = status;

        if (oldStatus != status) {
          if (oldStatus == 'Pending') _pendingCasesCount--;
          if (oldStatus == 'Resolved') _resolvedCasesCount--;

          if (status == 'Pending') _pendingCasesCount++;
          if (status == 'Resolved') _resolvedCasesCount++;
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  void assignDoctor(String caseId, String doctorName) {
    try {
      final index = _cases.indexWhere((c) => c.id == caseId);
      if (index != -1) {
        final oldCase = _cases[index];
        _cases[index] = LivestockCase(
          id: oldCase.id,
          title: oldCase.title,
          animalType: oldCase.animalType,
          date: oldCase.date,
          status: oldCase.status,
          symptoms: oldCase.symptoms,
          description: oldCase.description,
          doctorName: doctorName,
          imagePath: oldCase.imagePath,
        );
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<Map<String, dynamic>> runPrediction({
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (imageBytes != null && fileName != null) {
        final result = await AiService.analyzeImage(
          imageBytes: imageBytes,
          fileName: fileName,
          fever: _selectedFever,
          appetite: _selectedAppetite,
          lesions: _selectedLesions,
        );

        if (result['success']) {
          final data = result['data'];
          final String diagnosis = data['disease'] ?? 'Unknown';
          final double confidence = double.tryParse(data['confidence']?.toString() ?? '0.0') ?? 0.0;
          final String treatment = data['treatment']?.toString() ?? 'Consult a veterinarian.';

          final String messageText = "🤖 **AI Image Diagnostic Result**\n\n"
              "**Detected Condition:** $diagnosis (${confidence.toStringAsFixed(1)}% confidence)\n\n"
              "**Recommended Guidelines:**\n$treatment\n\n"
              "_Note: AI predictions are for guidance only. Please consult a qualified vet._";

          addChatMessage(ChatMessage(
            sender: 'ai',
            text: messageText,
            time: DateTime.now(),
          ));

          _selectedFever = 'Select';
          _selectedAppetite = 'Select';
          _selectedLesions = 'Select';
          notifyListeners();

          return {'success': true, 'diagnosis': diagnosis, 'treatment': treatment};
        } else {
          _errorMessage = result['error'];
          notifyListeners();
          return {'success': false, 'error': result['error']};
        }
      } else {
        final List<String> symptoms = [];
        if (_selectedFever != 'Select') symptoms.add('Fever: $_selectedFever');
        if (_selectedAppetite != 'Select') symptoms.add('Appetite: $_selectedAppetite');
        if (_selectedLesions != 'Select') symptoms.add('Lesions: $_selectedLesions');

        if (symptoms.isEmpty) {
          return {'success': false, 'error': 'Please select at least one symptom.'};
        }

        final result = await AiService.predictDisease(
          symptoms: symptoms,
          animalType: 'cow',
        );

        if (result['success']) {
          final List<dynamic> predictions = result['predictions'] ?? [];
          String messageText = "🤖 **AI Symptom Diagnostic Results**\n\n";

          if (predictions.isEmpty) {
            messageText += "No specific diseases matched. Please consult a veterinarian.";
          } else {
            messageText += "Possible Conditions based on database information:\n\n";
            for (var p in predictions) {
              messageText += "• **${p['name']}**\n"
                  "  _Description:_ ${p['description']}\n"
                  "  _Recommended treatment:_ ${p['treatment']}\n\n";
            }
          }
          messageText += "_Note: AI predictions are for guidance only. Please consult a qualified vet._";

          addChatMessage(ChatMessage(
            sender: 'ai',
            text: messageText,
            time: DateTime.now(),
          ));

          _selectedFever = 'Select';
          _selectedAppetite = 'Select';
          _selectedLesions = 'Select';
          notifyListeners();

          return {'success': true, 'predictions': predictions};
        } else {
          _errorMessage = result['error'];
          notifyListeners();
          return {'success': false, 'error': result['error']};
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'error': e.toString()};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendChatMessage(String query) async {
    addChatMessage(ChatMessage(
      sender: 'user',
      text: query,
      time: DateTime.now(),
    ));

    _isLoading = true;
    notifyListeners();

    try {
      final history = _chatHistory
          .skip(1)
          .map((m) => {
                'role': m.sender == 'user' ? 'user' : 'assistant',
                'content': m.text,
              })
          .toList();

      final result = await AiService.getChatResponse(query: query, history: history);
      String reply;
      if (result['success']) {
        reply = result['message'];
      } else {
        if (query.toLowerCase().contains('fever')) {
          reply = "For fever in cattle, ensure isolation from healthy animals, check rectal temperature, and provide cool water. If the temperature exceeds 103°F, please consult your assigned vet doctor immediately.";
        } else if (query.toLowerCase().contains('doctor') || query.toLowerCase().contains('vet')) {
          reply = "You can find nearby veterinary doctors in the 'Doctors' tab. There are active clinics currently available near Jaipur.";
        } else {
          reply = "Thank you for your question. I am searching the Pashudrishti database regarding: \"$query\". Please provide more details on the animal's symptoms (e.g. fever, skin lesions, appetite) so I can give you a better recommendation, or use the Symptom Analyzer Form.";
        }
      }

      addChatMessage(ChatMessage(
        sender: 'ai',
        text: reply,
        time: DateTime.now(),
      ));
    } catch (e) {
      addChatMessage(ChatMessage(
        sender: 'ai',
        text: "Error getting AI response. Please check your internet connection.",
        time: DateTime.now(),
      ));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Doctor _mapDoctor(Map<String, dynamic> json) {
    final id = json['id'].toString();
    final hash = id.hashCode;
    final latOffset = (hash % 100) / 5000.0 - 0.01;
    final lngOffset = ((hash >> 2) % 100) / 5000.0 - 0.01;
    return Doctor(
      id: id,
      name: json['name'] ?? 'Doctor',
      specialty: json['specialization'] ?? 'Veterinary Specialist',
      phone: json['phone'] ?? '+91 99999 99999',
      address: 'Clinic Location, Jaipur, Rajasthan',
      location: LatLng(26.9124 + latOffset, 75.7873 + lngOffset),
      rating: double.tryParse(json['rating']?.toString() ?? '5.0') ?? 5.0,
    );
  }

  LivestockCase _mapCase(Map<String, dynamic> json) {
    final id = json['id'].toString();
    
    String status = 'Pending';
    final dbStatus = json['status']?.toString().toLowerCase();
    if (dbStatus == 'in_progress') {
      status = 'Under Treatment';
    } else if (dbStatus == 'resolved') {
      status = 'Resolved';
    }

    final symptomsText = json['symptoms']?.toString() ?? '';
    List<String> symptoms = [];
    if (symptomsText.isNotEmpty) {
      if (symptomsText.contains(',')) {
        symptoms = symptomsText.split(',').map((s) => s.trim()).toList();
      } else {
        symptoms = [symptomsText];
      }
    }

    return LivestockCase(
      id: id,
      title: '${json['animal_type'] ?? 'Livestock'} Case #$id',
      animalType: json['animal_type'] ?? 'Unknown',
      date: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      status: status,
      symptoms: symptoms,
      description: json['notes'] ?? 'Disease identified: ${json['disease_name'] ?? 'Pending Review'}',
      doctorName: json['doctor_user_id'] != null ? 'Assigned Veterinarian' : null,
      imagePath: json['image_url'],
    );
  }
}
