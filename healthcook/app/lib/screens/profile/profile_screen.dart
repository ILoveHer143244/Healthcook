import 'package:flutter/material.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../widgets/app_image.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/rounded_text_field.dart';
import '../../widgets/selection_card.dart';

/// One option on the Health Condition, Allergies or Diet Preference card: name and a short note.
typedef _Option = ({String name, String note});

/// Figma "Setting Personal" / "Setting goals": Profile Settings with five tabs
/// (Personal, Health Condition, Allergies, Diet Preference, Notification), plus
/// Privacy & Security and Help & Support at the bottom.
///
/// Everything is kept in memory for now. Later it is loaded from and saved to the backend.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _tabs = ['Personal', 'Health Condition', 'Allergies', 'Diet Preference', 'Notification'];

  /// 8 per page. Page 1 is from Figma. Page 2 is a placeholder: change it to your final list.
  static const List<_Option> _conditions = [
    // Page 1
    (name: 'Diabetes', note: 'Blood sugar support'),
    (name: 'Hypertension', note: 'Heart & blood pressure'),
    (name: 'High cholesterol', note: 'Cholesterol management'),
    (name: 'Kidney disease', note: 'Kidney-friendly choices'),
    (name: 'Obesity', note: 'Low-calorie meals'),
    (name: 'Heart disease', note: 'General healthy eating'),
    (name: 'Gout', note: 'Low-purine meals'),
    (name: 'Fatty liver', note: 'General healthy eating'),
    // Page 2
    (name: 'Asthma', note: 'Anti-inflammatory foods'),
    (name: 'Anemia', note: 'Iron-rich meals'),
    (name: 'Stroke', note: 'Low-sodium meals'),
    (name: 'None', note: 'No health condition'),
  ];

  /// Same options as the sign-up Allergies screen. Not in Figma: same card as Health Condition.
  static const List<_Option> _allergies = [
    // Page 1
    (name: 'Shellfish', note: 'Shrimp, crab, clams'),
    (name: 'Fish', note: 'Bangus, tilapia, tuna'),
    (name: 'Peanuts', note: 'Peanut butter, kare-kare'),
    (name: 'Eggs', note: 'Eggs and baked goods'),
    (name: 'Milk', note: 'Milk, cheese, butter'),
    (name: 'Soy', note: 'Soy sauce, tofu, taho'),
    (name: 'Wheat (Gluten)', note: 'Bread, pasta, pancit canton'),
    (name: 'Tree nuts', note: 'Cashew, pili, almonds'),
    // Page 2
    (name: 'Sesame', note: 'Sesame seeds and oil'),
    (name: 'None', note: 'No food allergies'),
  ];

  /// Same options as the sign-up Diet Preference screen.
  static const List<_Option> _diets = [
    // Page 1
    (name: 'Lacto Vegetarian', note: 'No meat or eggs, dairy OK'),
    (name: 'Ovo Vegetarian', note: 'No meat or dairy, eggs OK'),
    (name: 'Low Carb', note: 'Less rice, bread and sweets'),
    (name: 'Pescatarian', note: 'Fish and seafood, no meat'),
    (name: 'Vegan', note: 'Plant foods only'),
    (name: 'Vegetarian', note: 'No meat, fish or poultry'),
    (name: 'Gluten Free', note: 'No wheat, barley or rye'),
    (name: 'Dairy Free', note: 'No milk, cheese or butter'),
    // Page 2
    (name: 'Halal', note: 'Halal-prepared meals'),
    (name: 'Low Fat', note: 'Less oil and fatty meat'),
    (name: 'Low Sodium', note: 'Less salt and sauces'),
    (name: 'None', note: 'No diet preference'),
  ];

  static const _notifications = [
    ('Meal Reminders', "Get notified when it's time to log your meals"),
    ('Water Reminder', 'Reminder to stay hydrated throughout the day'),
    ('Recipe Suggestion', 'Daily personalized recipe recommendations'),
    ('Achievement Alerts', 'Celebrate your milestones and streaks'),
    ('Weekly Reports', 'Summary of your progress and insights'),
  ];

  int _tab = 0;

  // Personal information. The saved values are shown on the top card;
  // the fields hold what the user is typing until Save Changes.
  var _saved = (first: 'Cris', last: 'Banquil', email: 'cris@email.com', age: '18', gender: 'Male');
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _age = TextEditingController();
  final _gender = TextEditingController();

  final Set<String> _selectedConditions = {'Diabetes'};
  final Set<String> _selectedAllergies = {};
  final Set<String> _selectedDiets = {};
  final Map<String, bool> _notificationOn = {for (final n in _notifications) n.$1: true};

  @override
  void initState() {
    super.initState();
    _resetFields();
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _age, _gender]) {
      c.dispose();
    }
    super.dispose();
  }

  void _resetFields() {
    _first.text = _saved.first;
    _last.text = _saved.last;
    _email.text = _saved.email;
    _age.text = _saved.age;
    _gender.text = _saved.gender;
  }

  void _save() {
    setState(() => _saved = (
          first: _first.text.trim(),
          last: _last.text.trim(),
          email: _email.text.trim(),
          age: _age.text.trim(),
          gender: _gender.text,
        ));
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Changes saved.')));
  }

  void _cancel() {
    setState(_resetFields);
    FocusScope.of(context).unfocus();
  }

  Future<void> _pickGender() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in const ['Male', 'Female', 'Prefer not to say'])
              ListTile(title: Text(g), onTap: () => Navigator.pop(context, g)),
          ],
        ),
      ),
    );
    if (choice != null) _gender.text = choice;
  }

  Future<void> _logOut() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to use HealthCook.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kRed),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      // The root navigator, so the bottom navigation bar is closed too.
      Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(Routes.login, (_) => false);
    }
  }

  void _toggle(Set<String> set, String name) =>
      setState(() => set.contains(name) ? set.remove(name) : set.add(name));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            const Text('Profile Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            const Text('Manage your account and preferences', style: TextStyle(fontSize: 12, color: kTextGrey)),
            const SizedBox(height: 16),
            _UserCard(name: '${_saved.first} ${_saved.last}'.trim(), email: _saved.email),
            const SizedBox(height: 14),
            _TabBar(tabs: _tabs, selected: _tab, onSelect: (i) => setState(() => _tab = i)),
            const SizedBox(height: 18),
            switch (_tab) {
              0 => _personalTab(),
              1 => _OptionCard(
                  key: const ValueKey('conditions'),
                  caption: 'Select your health condition',
                  options: _conditions,
                  selected: _selectedConditions,
                  onToggle: (name) => _toggle(_selectedConditions, name),
                ),
              2 => _OptionCard(
                  key: const ValueKey('allergies'),
                  caption: 'Select your food allergies',
                  options: _allergies,
                  selected: _selectedAllergies,
                  onToggle: (name) => _toggle(_selectedAllergies, name),
                ),
              3 => _OptionCard(
                  key: const ValueKey('diets'),
                  caption: 'Select your diet preference',
                  options: _diets,
                  selected: _selectedDiets,
                  onToggle: (name) => _toggle(_selectedDiets, name),
                ),
              _ => _notificationTab(),
            },
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LinkCard(
                    title: 'Privacy & Security',
                    subtitle: 'Manage your account security',
                    onTap: () => Navigator.pushNamed(context, Routes.privacySecurity),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LinkCard(
                    title: 'Help & Support',
                    onTap: () => Navigator.pushNamed(context, Routes.helpSupport),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _personalTab() {
    Widget pair(Widget a, Widget b) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(child: a), const SizedBox(width: 16), Expanded(child: b)],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(icon: Icons.person_outline, title: 'Personal Information'),
        const SizedBox(height: 14),
        pair(
          RoundedTextField(label: 'First Name', controller: _first),
          RoundedTextField(label: 'Last Name', controller: _last),
        ),
        const SizedBox(height: 14),
        pair(
          RoundedTextField(
            label: 'Email Address',
            hint: 'Example@gmail.com',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          RoundedTextField(label: 'Age', controller: _age, keyboardType: TextInputType.number),
        ),
        const SizedBox(height: 14),
        pair(
          RoundedTextField(
            label: 'Gender',
            controller: _gender,
            readOnly: true,
            onTap: _pickGender,
            suffixIcon: const Icon(Icons.keyboard_arrow_down),
          ),
          const SizedBox(),
        ),
        const SizedBox(height: 16),
        const Divider(color: kTextGrey, height: 1),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 10,
          runSpacing: 10,
          children: [
            PillButton(label: 'Log Out', icon: Icons.logout, style: PillStyle.red, height: 34, onPressed: _logOut),
            PillButton(label: 'Cancel', style: PillStyle.outline, height: 34, onPressed: _cancel),
            PillButton(label: 'Save Changes', height: 34, onPressed: _save),
          ],
        ),
      ],
    );
  }

  Widget _notificationTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          icon: Icons.notifications_none,
          title: 'Notification',
          circleColor: Color(0xFFCFE3FA),
          iconColor: Color(0xFF2F6FCB),
        ),
        const SizedBox(height: 10),
        for (final (title, subtitle) in _notifications) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: kTextGrey)),
            value: _notificationOn[title]!,
            onChanged: (on) => setState(() => _notificationOn[title] = on),
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF3D4EDB),
          ),
          const Divider(color: kTextGrey, height: 1),
        ],
      ],
    );
  }
}

/// Photo, name and email at the top.
/// Photo: assets/images/profile_avatar.jpg (later: the user's own photo).
class _UserCard extends StatelessWidget {
  const _UserCard({required this.name, required this.email});
  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: kTextGrey),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const ClipOval(child: AppImage('assets/images/profile_avatar.jpg', width: 48, height: 48)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text(email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, decoration: TextDecoration.underline)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The pill with Personal / Health Condition / Allergies / Diet Preference / Notification.
/// Longer labels get more room, so all five fit on one line.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.tabs, required this.selected, required this.onSelect});
  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border.all(color: kTextGrey),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++)
            Expanded(
              flex: tabs[i].length,
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == selected ? kMint : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tabs[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: i == selected ? kGreenText : kTextDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small round icon + bold title, e.g. "Personal Information" or "Notification".
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    this.circleColor = const Color(0xFFC8F2D6),
    this.iconColor = kGreenText,
  });
  final IconData icon;
  final String title;
  final Color circleColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      CircleAvatar(radius: 14, backgroundColor: circleColor, child: Icon(icon, size: 18, color: iconColor)),
      const SizedBox(width: 10),
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    ]);
  }
}

/// "Select your health condition" / "Select your diet preference": 8 options per page
/// (two columns), with the "< 1 2 >" pager. Tapping an option selects or unselects it.
class _OptionCard extends StatefulWidget {
  const _OptionCard({
    super.key,
    required this.caption,
    required this.options,
    required this.selected,
    required this.onToggle,
  });
  final String caption;
  final List<_Option> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard> {
  static const _perPage = 8;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final pageCount = (widget.options.length / _perPage).ceil();
    final start = (_page - 1) * _perPage;
    final shown = widget.options.sublist(start, (start + _perPage).clamp(0, widget.options.length));

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
      decoration: BoxDecoration(
        border: Border.all(color: kTextGrey),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.caption, style: const TextStyle(fontSize: 15, color: kTextGrey)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 2.6,
            children: [
              for (final o in shown)
                _OptionTile(
                  option: o,
                  selected: widget.selected.contains(o.name),
                  onTap: () => widget.onToggle(o.name),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: PageNumbers(page: _page, pageCount: pageCount, onPageTap: (p) => setState(() => _page = p)),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.selected, required this.onTap});
  final _Option option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Material(
      color: selected ? kMint : Colors.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: selected ? kGreen : kFieldBorder, width: selected ? 1.5 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(option.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              Text(option.note,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: kTextGrey)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Privacy & Security" and "Help & Support" at the bottom.
class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.title, this.subtitle, required this.onTap});
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: Colors.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(color: kTextGrey), borderRadius: radius),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 15,
                backgroundColor: Color(0xFFEDEDED),
                child: Icon(Icons.lock_outline, size: 16, color: kTextGrey),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(fontSize: 11, color: kTextGrey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
