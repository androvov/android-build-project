import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../services/game_service.dart';
import '../services/battery_service.dart';

class GameFormScreen extends StatefulWidget {
  final Game? game;

  const GameFormScreen({super.key, this.game});

  @override
  State<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends State<GameFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _notesController;
  String _platform = 'PC';
  int _significance = 3;
  String _genre = 'Action';
  DateTime? _acquisitionDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.game?.name ?? '');
    _notesController = TextEditingController(text: widget.game?.notes ?? '');
    if (widget.game != null) {
      _platform = widget.game!.platform;
      _significance = widget.game!.significance;
      _genre = widget.game!.genre;
      _acquisitionDate = widget.game!.acquisitionDate;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkCriticalBattery();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<bool> _checkCriticalBattery() async {
    final batteryService = context.read<BatteryService>();
    if (batteryService.isCriticalBattery) {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => _buildCriticalBatteryDialog(),
      );
      return result ?? false;
    }
    return true;
  }

  Widget _buildCriticalBatteryDialog() {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final darkPurple = const Color(0xFF3A1B5A);

    return AlertDialog(
      backgroundColor: darkPurple,
      title: Text('Critical Battery', style: TextStyle(color: pureWhite)),
      content: Text(
        'Battery is critically low. To avoid losing changes, complete save quickly or connect charger.',
        style: TextStyle(color: pureWhite),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel', style: TextStyle(color: pureWhite)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Continue Anyway', style: TextStyle(color: pureWhite)),
        ),
      ],
    );
  }

  Future<void> _saveGame() async {
    if (!_formKey.currentState!.validate()) return;

    final canProceed = await _checkCriticalBattery();
    if (!canProceed) return;

    setState(() => _isLoading = true);

    final game = Game(
      id: widget.game?.id,
      name: _nameController.text.trim(),
      platform: _platform,
      significance: _significance,
      genre: _genre,
      acquisitionDate: _acquisitionDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: widget.game?.createdAt,
      updatedAt: DateTime.now(),
    );

    final gameService = context.read<GameService>();
    final success = widget.game == null
        ? await gameService.addGame(game)
        : await gameService.updateGame(game);

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.game == null
                ? 'Game added successfully'
                : 'Game updated successfully',
          ),
          backgroundColor: const Color(0xFF6FCF97),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to save game'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        backgroundColor: deepBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: pureWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.game == null ? 'Add Game' : 'Edit Game',
          style: TextStyle(color: pureWhite),
        ),
        actions: [
          if (_isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: goldenYellow,
                    strokeWidth: 2,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: Icon(Icons.check, color: pureWhite),
              onPressed: _saveGame,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              style: TextStyle(color: pureWhite),
              decoration: InputDecoration(
                labelText: 'Game Name *',
                labelStyle: TextStyle(color: mutedGray),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: darkPurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: goldenYellow),
                  borderRadius: BorderRadius.circular(8),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Game name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _platform,
              style: TextStyle(color: pureWhite),
              dropdownColor: darkPurple,
              decoration: InputDecoration(
                labelText: 'Platform',
                labelStyle: TextStyle(color: mutedGray),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: darkPurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: goldenYellow),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: Game.platforms.map((platform) {
                return DropdownMenuItem(value: platform, child: Text(platform));
              }).toList(),
              onChanged: (value) {
                setState(() => _platform = value!);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _genre,
              style: TextStyle(color: pureWhite),
              dropdownColor: darkPurple,
              decoration: InputDecoration(
                labelText: 'Genre',
                labelStyle: TextStyle(color: mutedGray),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: darkPurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: goldenYellow),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: Game.genres.map((genre) {
                return DropdownMenuItem(value: genre, child: Text(genre));
              }).toList(),
              onChanged: (value) {
                setState(() => _genre = value!);
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Significance: ${Game.getSignificanceLabel(_significance)}',
              style: TextStyle(color: mutedGray, fontSize: 16),
            ),
            Slider(
              value: _significance.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              activeColor: goldenYellow,
              inactiveColor: darkPurple,
              label: Game.getSignificanceLabel(_significance),
              onChanged: (value) {
                setState(() => _significance = value.toInt());
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Acquisition Date',
                style: TextStyle(color: mutedGray),
              ),
              subtitle: Text(
                _acquisitionDate != null
                    ? '${_acquisitionDate!.day}/${_acquisitionDate!.month}/${_acquisitionDate!.year}'
                    : 'Not set',
                style: TextStyle(color: pureWhite),
              ),
              trailing: Icon(Icons.calendar_today, color: goldenYellow),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _acquisitionDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: goldenYellow,
                          surface: darkPurple,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (date != null) {
                  setState(() => _acquisitionDate = date);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              style: TextStyle(color: pureWhite),
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Personal Notes',
                labelStyle: TextStyle(color: mutedGray),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: darkPurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: goldenYellow),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: goldenYellow,
                foregroundColor: deepBlack,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(
                widget.game == null ? 'Add Game' : 'Update Game',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
