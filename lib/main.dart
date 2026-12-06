import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ===========================================================================
// PennyWise - a simple financial literacy app for teenagers.
// Single file, no external packages. Works in DartPad and as a Flutter web app.
//
// FILE MAP (search for these section titles):
//   1. App start + theme colors + helper functions
//   2. Shared widgets (cards, headings, money input, page layout)
//   3. App shell (header, screen switching, bottom navigation)
//   4. Home screen
//   5. Budget screen
//   6. Savings screen
//   7. Learn screen (Quiz + Money Decisions)
//   8. Expenses screen
// ===========================================================================

// Starts the app (entry point of every Flutter program).
void main() => runApp(const PennyWiseApp());

// ===========================================================================
// 1. THEME COLORS + HELPER FUNCTIONS
// ===========================================================================

// Colors used across the app (dark theme with a green accent).
const kGreen = Color(0xFF22C55E); // Main accent: icons, buttons, progress bars
const kGreenSoft = Color(0x3322C55E); // See-through green for selected items
const kBg = Color(0xFF000000); // Screen background
const kCard = Color(0xFF2B2B2B); // Card background
const kBorder = Color(0xFF444444); // Card outlines
const kMuted = Color(0xFFA8A8A8); // Grey text for descriptions
const kRed = Color(0xFFEF4444); // Errors and wrong answers

// Turns a number into dollars, e.g. 12 -> "$12.00".
String money(double v) => '\$${v.toStringAsFixed(2)}';

// Safely turns typed text into a number (returns 0 if the text isn't a number).
double toNum(String s) => double.tryParse(s.trim()) ?? 0;

// Formats a percentage: 50.0 -> "50", 37.5 -> "37.5".
String pct(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

// Root of the app: sets the title, the dark theme, and which screen loads first.
class PennyWiseApp extends StatelessWidget {
  const PennyWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PennyWise',
      debugShowCheckedModeBanner: false, // Hides the red "debug" banner
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(
          primary: kGreen,
          onPrimary: Colors.black,
          surface: kBg,
        ),
        // Style for every text box in the app.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kGreen, width: 2),
          ),
        ),
        // Style for solid green buttons (FilledButton).
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: kGreen,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        // Style for outlined green buttons (OutlinedButton).
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kGreen,
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: kGreen),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        // Style for the bottom navigation bar.
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: kBg,
          indicatorColor: kGreenSoft,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12),
          ),
        ),
      ),
      home: const AppShell(), // The first thing shown: header + pages + nav bar
    );
  }
}

// ===========================================================================
// 2. SHARED WIDGETS (reused on many screens)
// ===========================================================================

// A rounded grey box with an outline. Used for tiles, goals, results, etc.
// If "onTap" is given, the card becomes clickable.
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color borderColor;
  final EdgeInsets padding;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderColor = kBorder,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: kCard,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

// A bold section title such as "What would you like to do?".
class Heading extends StatelessWidget {
  final String text;
  const Heading(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      );
}

// A text box that only accepts numbers/decimals and shows a "$" prefix.
// Used for every money amount typed into the app.
class MoneyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? helper;

  const MoneyField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helper,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      // Blocks letters and symbols, only allows digits and a decimal point.
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      decoration: InputDecoration(
        labelText: label,
        prefixText: '\$ ',
        helperText: helper,
      ),
    );
  }
}

// Standard layout for a screen: big title, grey subtitle, then scrollable content.
class PageList extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const PageList({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: kMuted)),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

// ===========================================================================
// 3. APP SHELL: header + screen switching + bottom navigation bar
// ===========================================================================

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Which screen is showing: 0 Home, 1 Budget, 2 Savings, 3 Learn, 4 Expenses.
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          // Keeps the app phone-width when opened on a wide Chrome window.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                // Top header: app name on the left, wallet icon on the right.
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Text(
                        'PennyWise',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Spacer(),
                      Icon(Icons.account_balance_wallet_outlined,
                          color: kGreen),
                    ],
                  ),
                ),
                // Main area: shows ONE screen at a time based on "index".
                // IndexedStack keeps each screen's data when you switch tabs.
                Expanded(
                  child: IndexedStack(
                    sizing: StackFit.expand,
                    index: index,
                    children: [
                      // Home gets a function that switches the screen when a tile is tapped.
                      HomePage(onGo: (i) => setState(() => index = i)),
                      const BudgetPage(),
                      const SavingsPage(),
                      const LearnPage(),
                      const ExpensesPage(),
                    ],
                  ),
                ),
                // Bottom navigation bar: tapping an icon switches the screen.
                NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (i) => setState(() => index = i),
                  destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home, color: kGreen),
                        label: 'Home'),
                    NavigationDestination(
                        icon: Icon(Icons.calculate_outlined),
                        selectedIcon: Icon(Icons.calculate, color: kGreen),
                        label: 'Budget'),
                    NavigationDestination(
                        icon: Icon(Icons.track_changes_outlined),
                        selectedIcon: Icon(Icons.track_changes, color: kGreen),
                        label: 'Savings'),
                    NavigationDestination(
                        icon: Icon(Icons.school_outlined),
                        selectedIcon: Icon(Icons.school, color: kGreen),
                        label: 'Learn'),
                    NavigationDestination(
                        icon: Icon(Icons.receipt_long_outlined),
                        selectedIcon: Icon(Icons.receipt_long, color: kGreen),
                        label: 'Expenses'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// 4. HOME SCREEN
// ===========================================================================

class HomePage extends StatelessWidget {
  // Function from the shell that switches to another screen by number.
  final void Function(int) onGo;
  const HomePage({super.key, required this.onGo});

  // List of daily tips. One is picked each day.
  static const tips = [
    'Before buying something, ask yourself whether you need it or simply want it.',
    'Save first, spend second. Move money to savings as soon as you get it.',
    'Wait 24 hours before buying something you did not plan to buy.',
    'Small amounts add up. Saving \$5 a week is \$260 in a year.',
    'Track what you spend for one week. You may be surprised where it goes.',
    'An emergency fund covers surprise costs so you do not need to borrow.',
    'Compare prices before you buy. The same item can cost very different amounts.',
  ];

  @override
  Widget build(BuildContext context) {
    // Picks today's tip: counts days since Jan 1 and cycles through the list.
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    final tip = tips[dayOfYear % tips.length];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Welcome text at the top.
        const Text('Welcome back!', style: TextStyle(color: kMuted)),
        const SizedBox(height: 6),
        const Text(
          'Learn to manage your money.',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Small steps toward smarter financial habits.',
          style: TextStyle(color: kMuted),
        ),
        const SizedBox(height: 20),
        const Heading('What would you like to do?'),
        const SizedBox(height: 8),
        // First row of tiles: Budget and Savings. Tapping switches screens.
        _TileRow(
          children: [
            Expanded(
              child: _HomeTile(
                icon: Icons.calculate_outlined,
                title: 'Budget',
                subtitle: 'Organize your money.',
                onTap: () => onGo(1), // Switches to Budget screen
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HomeTile(
                icon: Icons.track_changes_outlined,
                title: 'Savings',
                subtitle: 'Track your goals.',
                onTap: () => onGo(2), // Switches to Savings screen
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Second row of tiles: Learn and Expenses.
        _TileRow(
          children: [
            Expanded(
              child: _HomeTile(
                icon: Icons.menu_book_outlined,
                title: 'Learn',
                subtitle: 'Quizzes and decisions.',
                onTap: () => onGo(3), // Switches to Learn screen
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _HomeTile(
                icon: Icons.receipt_long_outlined,
                title: 'Expenses',
                subtitle: 'Record your spending.',
                onTap: () => onGo(4), // Switches to Expenses screen
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Daily Money Tip card at the bottom of the home screen.
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: kGreen, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Daily Money Tip',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(tip),
            ],
          ),
        ),
      ],
    );
  }
}

// One clickable tile on the home screen (icon, title, short description).
class _HomeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kGreen, size: 28),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(color: kMuted, fontSize: 13)),
        ],
      ),
    );
  }
}

// A row of equal-height tiles. IntrinsicHeight gives the Row a finite height,
// which "stretch" needs. (Inside a ListView the height is otherwise unbounded,
// which crashes the layout.)
class _TileRow extends StatelessWidget {
  final List<Widget> children;
  const _TileRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

// ===========================================================================
// 5. BUDGET SCREEN
// Enter your money, split it into savings/needs/wants, see what's left.
// ===========================================================================

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  // Controllers read what the user has typed into each box.
  final totalC = TextEditingController();
  final savingsC = TextEditingController();
  final needsC = TextEditingController();
  final wantsC = TextEditingController();

  // Typed text converted to numbers.
  double get total => toNum(totalC.text);
  double get savings => toNum(savingsC.text);
  double get needs => toNum(needsC.text);
  double get wants => toNum(wantsC.text);

  // Calculates the money left after the three categories are subtracted.
  double get remaining => total - savings - needs - wants;

  // Shows what share of the total a category uses, e.g. "30% of your money".
  String share(double v) =>
      total > 0 ? '${(v / total * 100).toStringAsFixed(0)}% of your money' : '';

  // Fills in the boxes automatically using the 50/30/20 rule.
  void applySplit() {
    setState(() {
      savingsC.text = (total * 0.2).toStringAsFixed(2);
      needsC.text = (total * 0.5).toStringAsFixed(2);
      wantsC.text = (total * 0.3).toStringAsFixed(2);
    });
  }

  // Cleans up the controllers when the screen is removed.
  @override
  void dispose() {
    totalC.dispose();
    savingsC.dispose();
    needsC.dispose();
    wantsC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final over = remaining < 0; // True if the user spent more than they have
    return PageList(
      title: 'Budget Builder',
      subtitle: 'Split your money into savings, needs and wants.',
      children: [
        // Input: total money. Every box calls setState so "Money left" updates live.
        MoneyField(
          label: 'How much money do you have?',
          controller: totalC,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        // Input: savings amount.
        MoneyField(
          label: 'Savings',
          controller: savingsC,
          helper: share(savings),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        // Input: needs amount.
        MoneyField(
          label: 'Needs (food, transport, school)',
          controller: needsC,
          helper: share(needs),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        // Input: wants amount.
        MoneyField(
          label: 'Wants (games, treats, fun)',
          controller: wantsC,
          helper: share(wants),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        // Result card: shows "Money left". Green normally, red if over budget.
        AppCard(
          borderColor: over ? kRed : kGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Money left', style: TextStyle(color: kMuted)),
              const SizedBox(height: 4),
              Text(
                money(remaining),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: over ? kRed : kGreen,
                ),
              ),
              // Warning message that only appears when over budget.
              if (over)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                      'You have given away more than you have. Lower one of the categories.'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Button: auto-fills the 50/30/20 split (disabled until a total is entered).
        OutlinedButton(
          onPressed: total > 0 ? applySplit : null,
          child: const Text('Try the 50/30/20 split'),
        ),
        const SizedBox(height: 8),
        const Text(
          '50/30/20: 50% needs, 30% wants, 20% savings. It is a good starting point.',
          style: TextStyle(color: kMuted, fontSize: 13),
        ),
      ],
    );
  }
}

// ===========================================================================
// 6. SAVINGS SCREEN
// Create goals, add money to them, and watch the progress bars fill.
// ===========================================================================

// Data for one savings goal (name, target amount, amount saved so far).
class Goal {
  final String name;
  final double target;
  double saved;
  Goal(this.name, this.target, this.saved);

  // Calculates progress as a percentage from 0 to 100.
  double get percent =>
      target <= 0 ? 0 : (saved / target * 100).clamp(0, 100).toDouble();
}

class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> {
  final nameC = TextEditingController();
  final targetC = TextEditingController();
  final savedC = TextEditingController();
  final goals = <Goal>[]; // List of all goals the user has created

  // Creates a new goal from the form. Shows a message if something is missing.
  void addGoal() {
    final name = nameC.text.trim();
    final target = toNum(targetC.text);
    // Validation: needs a name and a target above $0.
    if (name.isEmpty || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Enter a goal name and a target above \$0.')),
      );
      return;
    }
    setState(() => goals.add(Goal(name, target, toNum(savedC.text))));
    // Clears the form and closes the keyboard.
    nameC.clear();
    targetC.clear();
    savedC.clear();
    FocusScope.of(context).unfocus();
  }

  // Opens a pop-up asking how much to add to a goal, then updates its progress.
  Future<void> addMoney(Goal g) async {
    final c = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add to ${g.name}'),
        content: MoneyField(label: 'Amount', controller: c),
        actions: [
          // Closes the pop-up without changing anything.
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          // Closes the pop-up and returns the typed amount.
          TextButton(
              onPressed: () => Navigator.pop(ctx, toNum(c.text)),
              child: const Text('Add money')),
        ],
      ),
    );
    // Adds the amount to the goal's saved total.
    if (amount != null && amount > 0) {
      setState(() => g.saved += amount);
    }
  }

  @override
  void dispose() {
    nameC.dispose();
    targetC.dispose();
    savedC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageList(
      title: 'Savings Goals',
      subtitle: 'Pick something to save for and watch your progress.',
      children: [
        // Form: goal name.
        TextField(
          controller: nameC,
          decoration: const InputDecoration(labelText: 'What are you saving for?'),
        ),
        const SizedBox(height: 12),
        // Form: target amount and amount saved so far, side by side.
        Row(
          children: [
            Expanded(child: MoneyField(label: 'Target', controller: targetC)),
            const SizedBox(width: 12),
            Expanded(
                child: MoneyField(label: 'Saved so far', controller: savedC)),
          ],
        ),
        const SizedBox(height: 12),
        // Button: creates the goal.
        FilledButton(onPressed: addGoal, child: const Text('Add goal')),
        const SizedBox(height: 16),
        // Empty state: message shown when there are no goals yet.
        if (goals.isEmpty)
          const AppCard(
            child: Text(
              'No goals yet. Add one above to start tracking.',
              style: TextStyle(color: kMuted),
            ),
          ),
        // One card per goal. Border turns green once the goal is complete.
        for (final g in goals)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              borderColor: g.percent >= 100 ? kGreen : kBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Goal name + delete button.
                  Row(
                    children: [
                      Expanded(
                        child: Text(g.name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      IconButton(
                        tooltip: 'Delete goal',
                        icon: const Icon(Icons.delete_outline, color: kMuted),
                        onPressed: () => setState(() => goals.remove(g)),
                      ),
                    ],
                  ),
                  // Text such as "$75.00 of $200.00".
                  Text('${money(g.saved)} of ${money(g.target)}',
                      style: const TextStyle(color: kMuted)),
                  const SizedBox(height: 10),
                  // Progress bar showing how close the goal is.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: g.percent / 100,
                      minHeight: 12,
                      backgroundColor: kBorder,
                      color: kGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Percentage label, or "Goal reached!" at 100%.
                  Text(
                    g.percent >= 100
                        ? 'Goal reached!'
                        : '${pct(g.percent)}% complete',
                    style: const TextStyle(
                        color: kGreen, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  // Button: opens the "add money" pop-up.
                  OutlinedButton(
                    onPressed: () => addMoney(g),
                    child: const Text('Add money'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ===========================================================================
// 7. LEARN SCREEN
// Holds two sections with a toggle at the top: Quiz and Money Decisions.
// ===========================================================================

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  int tab = 0; // 0 = Quiz, 1 = Decisions

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Toggle button at the top: switches between Quiz and Decisions.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Quiz')),
                ButtonSegment(value: 1, label: Text('Decisions')),
              ],
              selected: {tab},
              onSelectionChanged: (s) => setState(() => tab = s.first),
            ),
          ),
        ),
        // Shows either the quiz or the decisions section.
        Expanded(
          child: IndexedStack(
            sizing: StackFit.expand,
            index: tab,
            children: const [QuizView(), DecisionsView()],
          ),
        ),
      ],
    );
  }
}

// ---- Quiz data -------------------------------------------------------------

// One quiz question: the text, answer options, which option is correct
// (by position, starting at 0), and a short explanation.
class Question {
  final String text;
  final List<String> options;
  final int answer;
  final String explanation;
  const Question(this.text, this.options, this.answer, this.explanation);
}

// The full pool of quiz questions. Each quiz picks 5 at random.
// To add a question, copy one block below and edit it.
const questionBank = [
  Question(
    'What does a budget help you do?',
    [
      'Plan how to spend and save your money',
      'Earn more interest',
      'Avoid ever buying things',
      'Pay no taxes'
    ],
    0,
    'A budget is a plan for your money so you know where it is going.',
  ),
  Question(
    'In the 50/30/20 rule, what is the 20% usually for?',
    ['Wants', 'Savings', 'Needs', 'Taxes'],
    1,
    '50% needs, 30% wants and 20% savings.',
  ),
  Question(
    'Which of these is a need?',
    [
      'A new video game',
      'A concert ticket',
      'A bus pass to get to school',
      'Designer sneakers'
    ],
    2,
    'Needs are things you must have, like getting to school.',
  ),
  Question(
    'What is interest on a savings account?',
    [
      'Money the bank pays you for keeping money there',
      'A fee the bank charges you',
      'A type of tax',
      'The price of an item'
    ],
    0,
    'Banks pay you a little extra for saving with them.',
  ),
  Question(
    'What does income mean?',
    [
      'Money you spend',
      'Money you receive, like allowance or wages',
      'Money you owe',
      'Money you save'
    ],
    1,
    'Income is money coming in.',
  ),
  Question(
    'You want a \$60 item and save \$10 each week. How long will it take?',
    ['3 weeks', '6 weeks', '10 weeks', '60 weeks'],
    1,
    '\$60 divided by \$10 per week is 6 weeks.',
  ),
  Question(
    'What is an emergency fund?',
    [
      'Money for a vacation',
      'Savings set aside for unexpected costs',
      'A type of credit card',
      'Gift money'
    ],
    1,
    'It covers surprises like a broken phone so you do not need to borrow.',
  ),
  Question(
    'What is debt?',
    [
      'Money you owe to someone else',
      'Money in your savings',
      'Money you earned',
      'A store discount'
    ],
    0,
    'Debt is borrowed money that you have to pay back.',
  ),
];

// ---- Quiz screen -----------------------------------------------------------

class QuizView extends StatefulWidget {
  const QuizView({super.key});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  static const quizLength = 5; // How many questions per quiz
  late List<Question> questions; // The 5 questions chosen for this round
  late List<int> picked; // The answer the user picked for each question
  int current = 0; // Which question number is showing
  int? selected; // The option just tapped (null = not answered yet)
  bool finished = false; // True once all questions are answered

  @override
  void initState() {
    super.initState();
    start();
  }

  // Starts a fresh quiz: shuffles the bank, takes 5 questions, resets the score.
  void start() {
    questions = (List<Question>.from(questionBank)..shuffle(Random()))
        .take(quizLength)
        .toList();
    picked = [];
    current = 0;
    selected = null;
    finished = false;
  }

  // Calculates the score by counting correct answers.
  int get score {
    var s = 0;
    for (var i = 0; i < picked.length; i++) {
      if (picked[i] == questions[i].answer) s++;
    }
    return s;
  }

  // Saves the current answer and moves to the next question (or the results).
  void next() {
    setState(() {
      picked.add(selected ?? -1);
      selected = null;
      if (current + 1 >= questions.length) {
        finished = true;
      } else {
        current++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // When all questions are done, show the score screen instead.
    if (finished) return buildResults();
    final q = questions[current];
    final answered = selected != null;

    return PageList(
      title: 'Question ${current + 1} of ${questions.length}',
      subtitle: 'Pick the best answer.',
      children: [
        // Progress bar across the top of the quiz.
        LinearProgressIndicator(
          value: (current + (answered ? 1 : 0)) / questions.length,
          backgroundColor: kBorder,
          color: kGreen,
          minHeight: 6,
        ),
        const SizedBox(height: 16),
        // The question text.
        Text(q.text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        // Answer options. After tapping: correct = green, wrong pick = red.
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              borderColor: !answered
                  ? kBorder
                  : i == q.answer
                      ? kGreen
                      : i == selected
                          ? kRed
                          : kBorder,
              // Tapping records the answer (locked after the first tap).
              onTap: answered ? null : () => setState(() => selected = i),
              child: Row(
                children: [
                  Expanded(child: Text(q.options[i])),
                  if (answered && i == q.answer)
                    const Icon(Icons.check_circle, color: kGreen),
                  if (answered && i == selected && i != q.answer)
                    const Icon(Icons.cancel, color: kRed),
                ],
              ),
            ),
          ),
        // After answering: feedback text + Next button.
        if (answered) ...[
          const SizedBox(height: 4),
          Text(
            selected == q.answer
                ? 'Correct! ${q.explanation}'
                : 'Not quite. ${q.explanation}',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: next,
            child: Text(
                current + 1 >= questions.length ? 'See my score' : 'Next question'),
          ),
        ],
      ],
    );
  }

  // Score screen: shows the final score, a review of every answer, and a retry button.
  Widget buildResults() {
    return PageList(
      title: 'Quiz complete',
      subtitle: 'Here is how you did.',
      children: [
        // Big score card (e.g. "4 / 5") with an encouraging message.
        AppCard(
          borderColor: kGreen,
          child: Column(
            children: [
              Text(
                '$score / ${questions.length}',
                style: const TextStyle(
                    fontSize: 40, fontWeight: FontWeight.w800, color: kGreen),
              ),
              const SizedBox(height: 4),
              Text(score >= 4
                  ? 'Great work!'
                  : score >= 2
                      ? 'Good start. Try again to improve.'
                      : 'Keep practicing, you will get there.'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Heading('Correct answers'),
        // Review list: each question with the right answer (and the user's wrong pick).
        for (var i = 0; i < questions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              borderColor:
                  picked[i] == questions[i].answer ? kGreen : kRed,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(questions[i].text,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Answer: ${questions[i].options[questions[i].answer]}',
                      style: const TextStyle(color: kGreen)),
                  if (picked[i] != questions[i].answer)
                    Text(
                        picked[i] >= 0
                            ? 'You chose: ${questions[i].options[picked[i]]}'
                            : 'No answer chosen',
                        style: const TextStyle(color: kRed)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
        // Button: starts a new quiz with new random questions.
        FilledButton(
          onPressed: () => setState(start),
          child: const Text('Try again'),
        ),
      ],
    );
  }
}

// ---- Money Decisions data --------------------------------------------------

// One decision scenario: the situation, the choices, which choice is best
// (by position, starting at 0), and an explanation.
class Scenario {
  final String text;
  final List<String> options;
  final int best;
  final String explanation;
  const Scenario(this.text, this.options, this.best, this.explanation);
}

// All scenarios shown in the Decisions section. Copy a block to add more.
const scenarios = [
  Scenario(
    'You receive \$50 for your birthday. What would be the smartest decision?',
    [
      'Spend all \$50 immediately.',
      'Save some and spend some.',
      'Ignore your savings goals and buy whatever you want.'
    ],
    1,
    'Splitting the money lets you enjoy some of it while still moving toward your goals.',
  ),
  Scenario(
    'Your phone screen cracks. Repairs cost \$80 and you have \$120 saved. What do you do?',
    [
      'Repair it with your savings, then start rebuilding.',
      'Borrow \$80 from a friend with no plan to pay it back.',
      'Spend your savings on new shoes instead.'
    ],
    0,
    'This is what savings are for. Fix the problem, then rebuild your emergency fund.',
  ),
  Scenario(
    'Friends invite you to a \$30 concert. You are saving for a \$100 bike and have \$40.',
    [
      'Buy the ticket and pause the bike goal.',
      'Check your budget. Use "wants" money if you have it, otherwise skip this one.',
      'Borrow \$30 and hope for the best.'
    ],
    1,
    'Fun is fine when it fits your budget. Checking first keeps you in control.',
  ),
  Scenario(
    'A game is on sale with a banner saying "Only today!" You had not planned to buy it.',
    [
      'Buy it right now before the sale ends.',
      'Wait 24 hours and see if you still want it.',
      'Buy two so you save more.'
    ],
    1,
    'Sales create pressure. Waiting helps you separate real wants from impulse buys.',
  ),
];

// ---- Money Decisions screen ------------------------------------------------

class DecisionsView extends StatefulWidget {
  const DecisionsView({super.key});

  @override
  State<DecisionsView> createState() => _DecisionsViewState();
}

class _DecisionsViewState extends State<DecisionsView> {
  int current = 0; // Which scenario is showing
  int? chosen; // The option tapped (null = not chosen yet)

  @override
  Widget build(BuildContext context) {
    final s = scenarios[current];
    final answered = chosen != null;

    return PageList(
      title: 'Money Decisions',
      subtitle: 'Scenario ${current + 1} of ${scenarios.length}',
      children: [
        // The situation the user must decide on.
        Text(s.text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        // Choices labeled A, B, C. After tapping: best = green, wrong pick = red.
        for (var i = 0; i < s.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              borderColor: !answered
                  ? kBorder
                  : i == s.best
                      ? kGreen
                      : i == chosen
                          ? kRed
                          : kBorder,
              onTap: answered ? null : () => setState(() => chosen = i),
              child: Row(
                children: [
                  Text('${String.fromCharCode(65 + i)}.  ',
                      style: const TextStyle(
                          color: kGreen, fontWeight: FontWeight.w700)),
                  Expanded(child: Text(s.options[i])),
                ],
              ),
            ),
          ),
        // After choosing: explanation of the best approach + Next button.
        if (answered) ...[
          const SizedBox(height: 4),
          Text(
            chosen == s.best
                ? 'Smart choice! ${s.explanation}'
                : 'The best answer is ${String.fromCharCode(65 + s.best)}. ${s.explanation}',
          ),
          const SizedBox(height: 16),
          // Moves to the next scenario (loops back to the first after the last).
          FilledButton(
            onPressed: () => setState(() {
              chosen = null;
              current = (current + 1) % scenarios.length;
            }),
            child: const Text('Next scenario'),
          ),
        ],
      ],
    );
  }
}

// ===========================================================================
// 8. EXPENSES SCREEN
// Record purchases, pick a category, and see the total spent.
// ===========================================================================

// Data for one purchase (what it was, the price, and its category).
class Expense {
  final String name;
  final double amount;
  final String category;
  Expense(this.name, this.amount, this.category);
}

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  // Category choices shown as chips.
  static const categories = ['Food', 'Fun', 'Transport', 'Shopping', 'Other'];
  // Icon shown next to each purchase, based on its category.
  static const icons = {
    'Food': Icons.restaurant_outlined,
    'Fun': Icons.sports_esports_outlined,
    'Transport': Icons.directions_bus_outlined,
    'Shopping': Icons.shopping_bag_outlined,
    'Other': Icons.more_horiz,
  };

  final nameC = TextEditingController();
  final priceC = TextEditingController();
  final expenses = <Expense>[]; // List of all recorded purchases
  String category = categories.first; // Currently selected category chip

  // Calculates the total by adding up every purchase.
  double get total => expenses.fold(0.0, (sum, e) => sum + e.amount);

  // Adds a purchase to the top of the list. Shows a message if something is missing.
  void addExpense() {
    final name = nameC.text.trim();
    final price = toNum(priceC.text);
    // Validation: needs a name and a price above $0.
    if (name.isEmpty || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter what you bought and a price above \$0.')),
      );
      return;
    }
    setState(() => expenses.insert(0, Expense(name, price, category)));
    // Clears the form and closes the keyboard.
    nameC.clear();
    priceC.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    nameC.dispose();
    priceC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageList(
      title: 'Spending Tracker',
      subtitle: 'Write down what you spend to see where your money goes.',
      children: [
        // Total card: updates automatically whenever a purchase is added or deleted.
        AppCard(
          borderColor: kGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total spent', style: TextStyle(color: kMuted)),
              const SizedBox(height: 4),
              Text(money(total),
                  style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: kGreen)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Form: what was bought.
        TextField(
          controller: nameC,
          decoration: const InputDecoration(labelText: 'What did you buy?'),
        ),
        const SizedBox(height: 12),
        // Form: price.
        MoneyField(label: 'Price', controller: priceC),
        const SizedBox(height: 12),
        // Form: category chips (tap one to select it).
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in categories)
              ChoiceChip(
                label: Text(c),
                selected: category == c,
                selectedColor: kGreenSoft,
                onSelected: (_) => setState(() => category = c),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // Button: adds the purchase to the list.
        FilledButton(onPressed: addExpense, child: const Text('Add purchase')),
        const SizedBox(height: 16),
        const Heading('Your purchases'),
        // Empty state: message shown when there are no purchases yet.
        if (expenses.isEmpty)
          const AppCard(
            child: Text(
              'No purchases yet. Add your first one above.',
              style: TextStyle(color: kMuted),
            ),
          ),
        // One row per purchase: icon, name, category, price, delete button.
        for (final e in expenses)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(icons[e.category], color: kGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Text(e.category,
                            style:
                                const TextStyle(color: kMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(money(e.amount),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  // Deletes this purchase (the total updates automatically).
                  IconButton(
                    tooltip: 'Delete purchase',
                    icon: const Icon(Icons.close, color: kMuted, size: 20),
                    onPressed: () => setState(() => expenses.remove(e)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}