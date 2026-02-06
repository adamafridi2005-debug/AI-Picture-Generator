import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Picture Generator',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const PictureGeneratorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PictureGeneratorScreen extends StatefulWidget {
  const PictureGeneratorScreen({super.key});

  @override
  State<PictureGeneratorScreen> createState() => _PictureGeneratorScreenState();
}

class _PictureGeneratorScreenState extends State<PictureGeneratorScreen> {
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  Uint8List? _generatedImageBytes;

  bool _isGenerating = false;

  final List<String> _backgroundOptions = const [
    'Custom',
    'Beach',
    'Forest',
    'City',
    'Space',
  ];
  String _selectedBackground = 'Custom';
  final TextEditingController _customPromptController = TextEditingController();

  @override
  void dispose() {
    _customPromptController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 2048,
      imageQuality: 95,
    );
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
        _generatedImageBytes = null;
      });
    }
  }

  Future<void> _generate() async {
    if (_selectedImage == null) return;
    setState(() => _isGenerating = true);

    // TODO: Replace this block with a real API call later.
    // For now we "simulate" generation and just echo back the same image.
    await Future<void>.delayed(const Duration(seconds: 2));
    final bytes = await _selectedImage!.readAsBytes();

    setState(() {
      _generatedImageBytes = bytes;
      _isGenerating = false;
    });
  }

  String get _finalPrompt {
    if (_selectedBackground == 'Custom') {
      return _customPromptController.text.trim();
    }
    return 'Background: $_selectedBackground';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Picture Generator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Pick image
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('1) Pick an image',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        child: const Text('From Gallery'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => _pickImage(ImageSource.camera),
                        child: const Text('From Camera'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_selectedImage != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      height: 220,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: const Text('No image selected'),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Background options
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('2) Choose background',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedBackground,
                    items: _backgroundOptions
                        .map(
                          (opt) => DropdownMenuItem(
                            value: opt,
                            child: Text(opt),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => _selectedBackground = val);
                    },
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  if (_selectedBackground == 'Custom')
                    TextField(
                      controller: _customPromptController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Describe your background (e.g. "sunset beach")',
                        border: OutlineInputBorder(),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Generate button
          ElevatedButton.icon(
            onPressed: (_selectedImage == null || _isGenerating) ? null : _generate,
            icon: const Icon(Icons.auto_fix_high),
            label: Text(_isGenerating ? 'Generating...' : 'Generate AI Picture'),
          ),

          const SizedBox(height: 16),

          // Output
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('3) Result',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  if (_isGenerating)
                    const Center(child: CircularProgressIndicator())
                  else if (_generatedImageBytes != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _generatedImageBytes!,
                            height: 220,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Prompt used: ${_finalPrompt.isEmpty ? "(none)" : _finalPrompt}',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    )
                  else
                    const Text('No generated image yet'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
