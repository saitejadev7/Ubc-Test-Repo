import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


import '../models/template_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_stepper.dart';
import '../widgets/result_card.dart';
import '../widgets/template_grid.dart';
import '../widgets/upload_zone.dart';

/// Main screen composing all widgets in the 3-step workflow:
/// Upload → Select Templates → Generate → Download.
///
/// This is the Flutter equivalent of the entire `index.html`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final ApiService _api = ApiService();

  // State
  List<PdfFileEntry> _files = [];
  List<TemplateModel> _templates = [];
  Set<String> _selectedTemplates = {};
  bool _isLoading = false;

  // Progress
  bool _showProgress = false;
  List<ProgressStepData> _steps = _initialSteps();

  // Result
  bool _showResult = false;
  bool _resultSuccess = false;
  String? _downloadUrl;
  String? _errorMessage;

  // Ambient animation
  late final AnimationController _ambientController;
  late final Animation<double> _ambientAnimation;

  static List<ProgressStepData> _initialSteps() {
    return const [
      ProgressStepData(id: 'upload', label: 'Uploading documents...'),
      ProgressStepData(id: 'extract', label: 'Extracting text from PDF...'),
      ProgressStepData(id: 'ai', label: 'AI analyzing & structuring data...'),
      ProgressStepData(id: 'excel', label: 'Generating Excel workbook...'),
      ProgressStepData(id: 'done', label: 'Complete!'),
    ];
  }

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat(reverse: true);
    _ambientAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ambientController, curve: Curves.easeInOut),
    );
    _loadTemplates();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    try {
      final templates = await _api.getTemplates();
      setState(() => _templates = templates);
    } catch (e) {
      debugPrint('Failed to load templates: $e');
    }
  }

  bool get _canGenerate =>
      _files.isNotEmpty && _selectedTemplates.isNotEmpty && !_isLoading;

  void _updateStep(String id, StepStatus status) {
    setState(() {
      _steps = _steps.map((s) {
        if (s.id == id) return s.copyWith(status: status);
        return s;
      }).toList();
    });
  }

  void _markStepsDoneUpTo(String upToId) {
    final order = ['upload', 'extract', 'ai', 'excel', 'done'];
    final idx = order.indexOf(upToId);
    setState(() {
      _steps = _steps.map((s) {
        final sIdx = order.indexOf(s.id);
        if (sIdx < idx) return s.copyWith(status: StepStatus.done);
        if (sIdx == idx) return s.copyWith(status: StepStatus.active);
        return s;
      }).toList();
    });
  }

  Future<void> _generate() async {
    if (!_canGenerate) return;

    setState(() {
      _isLoading = true;
      _showProgress = true;
      _showResult = false;
      _steps = _initialSteps();
    });

    try {
      // Step 1: Upload
      _updateStep('upload', StepStatus.active);
      final uploadResponse = await _api.uploadFiles(_files);
      _updateStep('upload', StepStatus.done);

      // Step 2-3: Extract + AI (visual)
      _updateStep('extract', StepStatus.active);
      await Future.delayed(const Duration(milliseconds: 400));
      _markStepsDoneUpTo('ai');

      // Step 3-4: Generate (backend handles extract + AI + excel in one call)
      final genResponse = await _api.generateReport(
        sessionId: uploadResponse.sessionId,
        templateFilenames: _selectedTemplates.toList(),
      );

      // All done
      _markStepsDoneUpTo('done');
      _updateStep('done', StepStatus.done);

      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        _showResult = true;
        _resultSuccess = true;
        _downloadUrl = _api.getDownloadUrl(genResponse.downloadUrl);
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      // Mark current active step as error
      setState(() {
        _steps = _steps.map((s) {
          if (s.status == StepStatus.active) {
            return s.copyWith(status: StepStatus.error);
          }
          return s;
        }).toList();
        _showResult = true;
        _resultSuccess = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _steps = _steps.map((s) {
          if (s.status == StepStatus.active) {
            return s.copyWith(status: StepStatus.error);
          }
          return s;
        }).toList();
        _showResult = true;
        _resultSuccess = false;
        _errorMessage = e.toString();
      });
    } finally {
      setState(() => _isLoading = false);
      print("Download path $_downloadUrl");
    }
  }

  void _resetAll() {
    setState(() {
      _files = [];
      _selectedTemplates = {};
      _showProgress = false;
      _showResult = false;
      _steps = _initialSteps();
      _downloadUrl = null;
      _errorMessage = null;
    });
  }

  Future<void> _downloadFile() async {
    // if (_downloadUrl == null) return;
    // final uri = Uri.parse(_downloadUrl!);
    // if (await canLaunchUrl(uri)) {

    //   //FIX ME HEREE !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //   await launchUrl(uri, mode: LaunchMode.externalApplication);
    // }

    if (_downloadUrl == null) return;
    final url = Uri.parse(
      _downloadUrl!,
    );

    try {
  final result = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    print('launchUrl result: $result');
  } catch (e) {
    print('launchUrl error: $e');
  }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Stack(
        children: [
          // Ambient background gradient
          _AmbientBackground(animation: _ambientAnimation),

          // Main content
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 395),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Header ──
                      _buildHeader(),
                      const SizedBox(height: 10),

                      // ── Step 1: Upload ──
                      _buildCard(
                        step: 1,
                        title: 'Upload PDF Documents',
                        child: UploadZone(
                          files: _files,
                          onFilesChanged: (files) =>
                              setState(() => _files = files),
                        ),
                      ),

                      // ── Step 2: Select Templates ──
                      _buildCard(
                        step: 2,
                        title: 'Select Excel Templates',
                        child: TemplateGrid(
                          templates: _templates,
                          selectedFilenames: _selectedTemplates,
                          onSelectionChanged: (sel) =>
                              setState(() => _selectedTemplates = sel),
                        ),
                      ),

                      // ── Generate Button ──
                      const SizedBox(height: 4),
                      Center(child: _buildGenerateButton()),
                      const SizedBox(height: 10),

                      // ── Progress Card ──
                      if (_showProgress)
                        _buildCard(
                          title: 'Processing',
                          child: ProgressStepper(steps: _steps),
                        ),

                      // ── Result Card ──
                      if (_showResult)
                        ResultCard(
                          isSuccess: _resultSuccess,
                          downloadUrl: _downloadUrl,
                          errorMessage: _errorMessage,
                          selectedCount: _selectedTemplates.length,
                          onReset: _resetAll,
                          onDownload: _resultSuccess ? _downloadFile : null,
                        ),

                      const SizedBox(height: 10),

                      // ── Footer ──
                      const Center(
                        child: Text(
                          'Built with Gemini AI • 100% Free & Open',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // Sub-builders
  // ──────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppGradients.accentGradient,
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGlow,
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text('📊', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 8),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.textPrimary, AppColors.accentLight],
              ).createShader(bounds),
              child: const Text(
                'PDF → Excel Generator',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: const Text(
            'Upload any PDF document, select the templates you need, '
            'and let AI extract & structure the data into Excel.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    int? step,
    required String title,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card title
          Row(
            children: [
              if (step != null) ...[
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: AppGradients.accentGradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$step',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildGenerateButton() {
    return MouseRegion(
      cursor:
          _canGenerate ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTap: _canGenerate ? _generate : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _canGenerate ? 1.0 : 0.5,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
            decoration: BoxDecoration(
              gradient: AppGradients.accentGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: _canGenerate
                  ? [
                      BoxShadow(
                        color: AppColors.accentGlow,
                        blurRadius: 14,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              _isLoading ? '⏳ Processing...' : '⚡ Generate Excel Report',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated ambient radial gradients in the background.
class _AmbientBackground extends StatelessWidget {
  final Animation<double> animation;

  const _AmbientBackground({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final dx = -animation.value * 0.02;
        final dy = -animation.value * 0.01;
        final rotation = animation.value * 0.035; // ~2 degrees in radians

        return Positioned.fill(
          child: Transform(
            transform: Matrix4.identity()
              ..translate(
                MediaQuery.of(context).size.width * dx,
                MediaQuery.of(context).size.height * dy,
              )
              ..rotateZ(rotation),
            alignment: Alignment.center,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.4, -0.6),
                  radius: 1.2,
                  colors: [
                    AppColors.accent.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.4, 0.6),
                    radius: 1.2,
                    colors: [
                      AppColors.purple.withValues(alpha: 0.06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
