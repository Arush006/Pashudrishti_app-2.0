import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _chatInputController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  final List<String> _feverOptions = ['Select', 'No Fever', 'Mild Fever', 'High Fever'];
  final List<String> _appetiteOptions = ['Select', 'Normal', 'Decreased', 'No Appetite'];
  final List<String> _lesionsOptions = ['Select', 'None', 'Mouth Lesions', 'Skin Lesions', 'Foot Lesions'];

  @override
  void dispose() {
    _scrollController.dispose();
    _chatInputController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image selected: ${image.name}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          // 1. Purple Gradient Header Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Livestock Assistant',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 4),
                Text(
                  'Smart recommendations for your animal health',
                  style: TextStyle(color: const Color(0xFFE0E0E0), fontSize: 13),
                ),
              ],
            ),
          ),

          // 2. Chat Log & Dropdown Controls
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Quick Actions Row
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        _buildQuickActionChip('Disease Detection', appState),
                        _buildQuickActionChip('Medicine Suggestion', appState),
                        _buildQuickActionChip('Treatment Guide', appState),
                        _buildQuickActionChip('Prevention Tips', appState),
                      ],
                    ),
                  ),

                  // Chat Message Bubbles
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: appState.chatHistory.length,
                    itemBuilder: (context, index) {
                      final msg = appState.chatHistory[index];
                      final isUser = msg.sender == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser ? const Color(0xFF185ADB) : Colors.grey[200],
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(0),
                              bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(16),
                            ),
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (msg.imagePath != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    File(msg.imagePath!),
                                    height: 120,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              Text(
                                msg.text,
                                style: TextStyle(
                                  color: isUser ? Colors.white : Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const Divider(height: 32),

                  // Symptom Input Forms (matching Screenshot 3 & 4)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Symptom Analyzer Form',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 16),

                            // Upload Image
                            const Text('Upload Image', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                height: 100,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.blue[50]!.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.blue[300]!,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: _selectedImage == null
                                    ? const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.image_outlined, color: Color(0xFF185ADB), size: 30),
                                          SizedBox(height: 4),
                                          Text(
                                            'Choose File',
                                            style: TextStyle(color: Color(0xFF185ADB), fontWeight: FontWeight.bold, fontSize: 12),
                                          ),
                                        ],
                                      )
                                    : Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.file(
                                              File(_selectedImage!.path),
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                            ),
                                          ),
                                          Positioned(
                                            right: 8,
                                            top: 8,
                                            child: GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _selectedImage = null;
                                                });
                                              },
                                              child: const CircleAvatar(
                                                radius: 12,
                                                backgroundColor: Colors.red,
                                                child: Icon(Icons.close, color: Colors.white, size: 14),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Fever Dropdown
                            const Text('Fever', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: appState.selectedFever,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: _feverOptions.map((opt) {
                                return DropdownMenuItem(value: opt, child: Text(opt));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) appState.setFever(val);
                              },
                            ),
                            const SizedBox(height: 12),

                            // Appetite Dropdown
                            const Text('Appetite', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: appState.selectedAppetite,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: _appetiteOptions.map((opt) {
                                return DropdownMenuItem(value: opt, child: Text(opt));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) appState.setAppetite(val);
                              },
                            ),
                            const SizedBox(height: 12),

                            // Lesions Dropdown
                            const Text('Lesions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: appState.selectedLesions,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: _lesionsOptions.map((opt) {
                                return DropdownMenuItem(value: opt, child: Text(opt));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) appState.setLesions(val);
                              },
                            ),
                            const SizedBox(height: 20),

                            // Predict Button
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF78909C), // Slate grey button matching Screenshot 3
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                icon: const Icon(Icons.flash_on, size: 18),
                                label: const Text('Predict', style: TextStyle(fontWeight: FontWeight.bold)),
                                onPressed: () async {
                                  // Build a user message first showing what symptoms were checked
                                  String summary = "Symptom Analysis Request:\n";
                                  if (_selectedImage != null) summary += "• Image Uploaded\n";
                                  if (appState.selectedFever != 'Select') summary += "• Fever: ${appState.selectedFever}\n";
                                  if (appState.selectedAppetite != 'Select') summary += "• Appetite: ${appState.selectedAppetite}\n";
                                  if (appState.selectedLesions != 'Select') summary += "• Lesions: ${appState.selectedLesions}\n";

                                  if (_selectedImage == null && 
                                      appState.selectedFever == 'Select' && 
                                      appState.selectedAppetite == 'Select' && 
                                      appState.selectedLesions == 'Select') {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Please upload an image or select a symptom')),
                                    );
                                    return;
                                  }

                                  appState.addChatMessage(ChatMessage(
                                    sender: 'user',
                                    text: summary.trim(),
                                    time: DateTime.now(),
                                    imagePath: _selectedImage?.path,
                                  ));

                                  // Run AI prediction with image bytes
                                  if (_selectedImage != null) {
                                    final bytes = await _selectedImage!.readAsBytes();
                                    await appState.runPrediction(imageBytes: bytes, fileName: _selectedImage!.name);
                                  } else {
                                    await appState.runPrediction();
                                  }

                                  setState(() {
                                    _selectedImage = null; // reset image picker after analysis
                                  });

                                  _scrollToBottom();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // 3. Chat Input Box (Text area)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatInputController,
                    decoration: InputDecoration(
                      hintText: 'Ask your question...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Colors.grey[100],
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    onSubmitted: (text) => _sendTextMessage(appState),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF185ADB),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: () => _sendTextMessage(appState),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionChip(String title, AppState appState) {
    return ActionChip(
      avatar: const Icon(Icons.flash_on, size: 14, color: Color(0xFF185ADB)),
      label: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      backgroundColor: const Color(0xFF185ADB).withOpacity(0.08),
      side: BorderSide.none,
      onPressed: () {
        appState.addChatMessage(ChatMessage(
          sender: 'user',
          text: 'Requesting guidelines for: $title',
          time: DateTime.now(),
        ));

        String replyText = "";
        if (title == 'Disease Detection') {
          replyText = "🔍 **Disease Detection Guidelines:**\nTo detect disease early, examine the animal daily. Look for: abnormal body temperature, nasal discharge, coughing, sudden drops in milk output, skin lesions, and lameness. Use the Symptom Analyzer Form below for a fast estimate.";
        } else if (title == 'Medicine Suggestion') {
          replyText = "💊 **Medicine Guidelines:**\nStandard supportive drugs include fever reducers (like Paracetamol or Meloxicam bolus) and skin ointments (zinc oxide). Antiseptic washes (potassium permanganate) help clean wounds. Always consult an assigned Vet doctor before administering antibiotics.";
        } else if (title == 'Treatment Guide') {
          replyText = "📋 **Treatment Protocol:**\n1. Isolate the affected animal to prevent transmission.\n2. Ensure plenty of shade and clean drinking water.\n3. Feed soft green fodder if mouth lesions exist.\n4. Administer vet-prescribed supportive medication regularly.";
        } else {
          replyText = "🛡️ **Prevention Protocol:**\n• Maintain strict sanitation in cow sheds.\n• Vaccinate animals annually for FMD and Lumpy Skin Disease.\n• Keep new animals isolated for 14 days before introducing them to the herd.";
        }

        appState.addChatMessage(ChatMessage(
          sender: 'ai',
          text: replyText,
          time: DateTime.now(),
        ));

        _scrollToBottom();
      },
    );
  }

  void _sendTextMessage(AppState appState) {
    final text = _chatInputController.text.trim();
    if (text.isEmpty) return;

    appState.addChatMessage(ChatMessage(
      sender: 'user',
      text: text,
      time: DateTime.now(),
    ));

    _chatInputController.clear();
    _scrollToBottom();

    // Mock response after short delay
    Future.delayed(const Duration(seconds: 1), () {
      String response = "Thank you for your question. I am searching the Pashudrishti database regarding: \"$text\". ";
      if (text.toLowerCase().contains('fever')) {
        response += "For fever in cattle, ensure isolation from healthy animals, check rectal temperature, and provide cool water. If the temperature exceeds 103°F, please consult your assigned vet doctor immediately.";
      } else if (text.toLowerCase().contains('doctor') || text.toLowerCase().contains('vet')) {
        response += "You can find nearby veterinary doctors in the 'Doctors' tab. There are active clinics currently available near Jaipur.";
      } else {
        response += "Please provide more details on the animal's symptoms (e.g. fever, skin lesions, appetite) so I can give you a better recommendation, or use the Symptom Analyzer Form.";
      }

      appState.addChatMessage(ChatMessage(
        sender: 'ai',
        text: response,
        time: DateTime.now(),
      ));

      _scrollToBottom();
    });
  }
}
