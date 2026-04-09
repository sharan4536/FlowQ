import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/hydration_provider.dart';
import '../widgets/progress_ring.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiController;
  bool _wasGoalReached = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _showCustomAddDialog(BuildContext context, HydrationProvider hydration) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white.withOpacity(0.95),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add Custom Amount', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Amount (ml)',
            suffixText: 'ml',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val > 0) {
                HapticFeedback.mediumImpact();
                hydration.addWater(val);
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.transparent, // Let main_screen background show through
          appBar: AppBar(
            title: Row(
              children: [
                Image.asset('assets/logo.png', width: 32, height: 32),
                const SizedBox(width: 12),
                const Text('FlowQ'),
              ]
            ),
            actions: [
              Consumer<HydrationProvider>(
                builder: (context, hydration, _) {
                   return Padding(
                     padding: const EdgeInsets.only(right: 16.0),
                     child: Row(
                       children: [
                         const Icon(Icons.local_fire_department_rounded, color: Colors.orangeAccent),
                         const SizedBox(width: 4),
                         Text(
                           '${hydration.currentStreak}', 
                           style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 20)
                         ),
                         const SizedBox(width: 8),
                       ],
                     ),
                   ).animate().fade(duration: 500.ms).slideX(begin: 0.2, end: 0);
                }
              )
            ],
          ),
          body: Consumer<HydrationProvider>(
            builder: (context, hydration, child) {
              final remaining = (hydration.dailyGoalMl - hydration.todaysConsumed).clamp(0, double.infinity).toInt();
              
              // Trigger Confetti
              if (remaining <= 0 && !_wasGoalReached && hydration.todaysConsumed > 0) {
                _wasGoalReached = true;
                _confettiController.play();
                HapticFeedback.heavyImpact();
              } else if (remaining > 0) {
                _wasGoalReached = false;
              }
              
              return SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ProgressRing(
                      progress: hydration.todaysProgress,
                      consumed: hydration.todaysConsumed,
                      goal: hydration.dailyGoalMl,
                    ).animate().fade(duration: 800.ms, curve: Curves.easeOut).scale(begin: const Offset(0.8, 0.8)),
                    
                    Text(
                      remaining > 0 ? '$remaining ml remaining today' : 'Goal Reached! 🥳',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: remaining > 0 ? Colors.blueGrey : AppTheme.primaryTeal,
                        letterSpacing: 0.5,
                      ),
                    ).animate(target: remaining <= 0 ? 1 : 0)
                     .tint(color: AppTheme.primaryTeal, end: 1)
                     .shake(hz: 3, curve: Curves.easeInOut),
                     
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _QuickAddBtn(amount: 250, onTap: () {
                            HapticFeedback.lightImpact();
                            hydration.addWater(250);
                          }).animate().fade(delay: 200.ms).slideY(begin: 0.2),
                          
                          _QuickAddBtn(amount: 500, onTap: () {
                            HapticFeedback.lightImpact();
                            hydration.addWater(500);
                          }).animate().fade(delay: 300.ms).slideY(begin: 0.2),
                          
                          _QuickAddBtn(amount: 1000, onTap: () {
                            HapticFeedback.lightImpact();
                            hydration.addWater(1000);
                          }).animate().fade(delay: 400.ms).slideY(begin: 0.2),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _showCustomAddDialog(context, hydration);
                      },
                      icon: const Icon(Icons.add_rounded, color: AppTheme.primaryBlue),
                      label: const Text('Custom Amount', style: TextStyle(color: AppTheme.primaryBlue, fontSize: 16, fontWeight: FontWeight.bold)),
                    ).animate().fade(delay: 500.ms)
                  ],
                ),
              );
            },
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [AppTheme.primaryAqua, AppTheme.primaryTeal, AppTheme.primaryBlue, Colors.white],
            gravity: 0.2,
            emissionFrequency: 0.05,
          ),
        ),
      ],
    );
  }
}

class _QuickAddBtn extends StatefulWidget {
  final int amount;
  final VoidCallback onTap;
  
  const _QuickAddBtn({required this.amount, required this.onTap});

  @override
  State<_QuickAddBtn> createState() => _QuickAddBtnState();
}

class _QuickAddBtnState extends State<_QuickAddBtn> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withOpacity(_isPressed ? 0.05 : 0.15),
                blurRadius: _isPressed ? 10 : 20,
                offset: Offset(0, _isPressed ? 4 : 8),
              ),
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.water_drop_rounded, color: AppTheme.primaryAqua, size: 32),
              const SizedBox(height: 8),
              Text('+${widget.amount}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.backgroundDark, fontSize: 16)),
            ],
          ),
        ).animate(onPlay: (controller) => controller.repeat(reverse: true))
         .shimmer(duration: 2000.ms, color: AppTheme.primaryAqua.withOpacity(0.1)),
      ),
    );
  }
}
