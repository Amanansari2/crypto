
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/utils/constants/app_colors.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  static const Color blue = Color(0xFF4969E8);
  static const Color cyan = Colors.blue;
  static const Color backgroundColor = Color(0xFF090B12);
  static const Color cardColor = Color(0xFF11131C);
  static const Color borderColor = Color(0xFF252832);
  static const Color mutedColor = Color(0xFF718096);

  static const String referralCode = 'Terminal';
  static const String referralLink =
      'https://terminal1.io/signup?ref=Terminal';

  Future<void> _copyText(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? backgroundColor : const Color(0xFFF5F7FB);
    final card = isDark ? cardColor : Colors.white;
    final border = isDark ? borderColor : const Color(0xFFE1E7F0);
    final text = isDark ? Colors.white : const Color(0xFF172B4D);
    final muted = isDark ? mutedColor : const Color(0xFF718096);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Referral Program',
          style: TextStyle(
            color: text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: IconThemeData(color: text),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHero(context, card, border, text, muted),
            const SizedBox(height: 75),
            _buildProcess(card, border, text, muted),
            const SizedBox(height: 65),
            _buildOverview(context, card, border, text, muted),
            const SizedBox(height: 45),
            _buildHistory(card, border, text, muted),
            const SizedBox(height: 55),
            _buildRules(card, border, text, muted),
            const SizedBox(height: 45),
            GestureDetector(
                onTap: (){
                  context.pushNamed(RouteNames.rewardReferralPolicyName);
                },
                child: _buildTermsCard(text, border)),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(
      BuildContext context,
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    return Column(
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(
              color: text,
              fontSize: 35,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
            children: const [
              TextSpan(
                text: '30%',
                style: TextStyle(color: cyan),
              ),
              TextSpan(text: ' Commission Rebate.\nInvite Your Friends Now.'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          "Get 30% of your friends' subscription fees. Invite now and profit together.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: muted,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 38),

        Container(
          constraints: const BoxConstraints(maxWidth: 560),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Commission Rate',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              const Text(
                '30%',
                style: TextStyle(
                  color: cyan,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 22),

              _copyRow(
                context,
                label: 'Referral Code',
                value: referralCode,
                card: card,
                border: border,
                muted: muted,
              ),
              const SizedBox(height: 12),
              _copyRow(
                context,
                label: 'Referral Link',
                value: referralLink,
                card: card,
                border: border,
                muted: muted,
              ),
              const SizedBox(height: 22),

              _socialRow(muted),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [cyan, blue],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: ElevatedButton(
                    onPressed: () => _copyText(context, referralLink),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Invite Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _copyRow(
      BuildContext context, {
        required String label,
        required String value,
        required Color card,
        required Color border,
        required Color muted,
      }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: () => _copyText(context, value),
            child: const Icon(
              Icons.copy_outlined,
              size: 18,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialRow(Color muted) {
    final social = [
      (Icons.send_outlined, 'Telegram'),
      (Icons.facebook, 'Facebook'),
      (Icons.close, 'X'),
      (Icons.camera_alt_outlined, 'Instagram'),
      (Icons.chat_bubble_outline, 'Whatsapp'),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 12,
      children: social.map((item) {
        return Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Icon(item.$1, color: muted, size: 14),
            ),
            const SizedBox(height: 7),
            Text(
              item.$2,
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildProcess(
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    final steps = [
      (
      Icons.link,
      'STEP 01',
      'Share your referral link',
      'Send your referral code or link and invite friends to sign up for a Terminal account.',
      ),
      (
      Icons.people_outline,
      'STEP 02',
      'Invite Friends To Sign Up',
      'Once your referees complete sign-up, their accounts will be automatically linked to you.',
      ),
      (
      Icons.account_balance_wallet_outlined,
      'STEP 03',
      'Friends purchase subscription, You Earn 30% Commission',
      "Get 30% of Your Friends' subscription Fee as a Rebate.",
      ),
    ];

    return Column(
      children: [
        _sectionHeading(
          'SIMPLE PROCESS',
          'How can I get rewarded',
          'Three steps, no waiting period — invite friends and start earning the moment they purchase subscription.',
          text,
          muted,
        ),
        const SizedBox(height: 35),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 750 ? 3 : 1;
            final spacing = 14.0;
            final width = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - spacing * 2) / 3;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: steps.asMap().entries.map((entry) {
               final step = entry.value;
                return SizedBox(
                  width: width,
                  child: _stepCard(
                    step.$1,
                    step.$2,
                    step.$3,
                    step.$4,
                    card,
                    border,
                    text,
                    muted,
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _stepCard(
      IconData icon,
      String label,
      String title,
      String description,
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: const BoxConstraints(minHeight: 230),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              _iconBox(icon),

          const SizedBox(height: 15),
          const Text(
            '',
            style: TextStyle(fontSize: 1),
          ),
          Text(
            label,
            style: const TextStyle(
              color: cyan,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            title,
            style: TextStyle(
              color: text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: TextStyle(
              color: muted,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(
      BuildContext context,
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'DASHBOARD',
          'Referral Overview',
          null,
          text,
          muted,
          centered: false,
        ),
        const SizedBox(height: 25),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            final width = wide
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: width,
                  child: _overviewCard(
                    title: 'TOTAL REFERRALS',
                    value: '0',
                    icon: Icons.people_outline,
                    card: card,
                    border: border,
                    text: text,
                    muted: muted,
                    footer: true,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _overviewCard(
                    title: 'TOTAL COMMISSION',
                    value: '0.00',
                    icon: Icons.account_balance_wallet_outlined,
                    card: card,
                    border: border,
                    text: text,
                    muted: muted,
                    points: true,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _overviewCard({
    required String title,
    required String value,
    required IconData icon,
    required Color card,
    required Color border,
    required Color text,
    required Color muted,
    bool footer = false,
    bool points = false,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 235),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: muted,
                        fontSize: 11,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            color: text,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (points) ...[
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Text(
                              'Points',
                              style: TextStyle(
                                color: muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              _iconBox(icon),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: border),
          const SizedBox(height: 12),
          if (footer)
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFF70D2E9).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  _iconBox(Icons.auto_awesome, small: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "You're one step from your first commission — copy your link and send your first invite.",
                      style: TextStyle(
                        color: muted,
                        fontSize: 11,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (points)
            Text(
              'Your accumulated referral commission, updated in real time as friends purchase subscription.',
              style: TextStyle(
                color: muted,
                fontSize: 13,
                height: 1.7,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistory(
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Referral History',
                  style: TextStyle(
                    color: text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Track your invited users and referral commissions.',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Divider(color: border, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
            ),
            child: Row(
              children: [
                _historyHeading('INVITEE UID', 2, muted),
                _historyHeading('COMMISSION', 2, muted),
                _historyHeading('REGISTRATION DATE', 2, muted),
              ],
            ),
          ),
          Divider(color: border, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 42),
            child: Center(
              child: Column(
                children: [
                  _iconBox(Icons.people_outline),
                  const SizedBox(height: 14),
                  Text(
                    'No referral history yet',
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Invite your friends to start building your network.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyHeading(String value, int flex, Color muted) {
    return Expanded(
      flex: flex,
      child: Text(
        value,
        style: TextStyle(
          color: muted,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildRules(
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    final rules = [
      (
      '1. Referral and Commission Mechanism',
      "Users who sign up on Terminal using a referrer's referral code or link will generate a commission for the referrer with each Subscription.",
      ),
      (
      '2. Commission Rate',
      'The standard commission rate for subscription is 30%.',
      ),
      (
      '3. How to Participate',
      'Share your referral code or link with friends who have not yet registered on Terminal. Commissions will be automatically credited once your referee completes a valid subscription. If you have any questions, please contact our online customer service.',
      ),
      (
      '4. Commission Distribution',
      'Subscription commissions are calculated and distributed approximately 1 hour after each subscription. Due to the high volume of data processing, there may be a delay in distribution. Terminal reserves the right and sole discretion to determine the time required to calculate and distribute the commission from time to time.',
      ),
      (
      '5. Referral Restrictions',
      'Referral Points are awarded only after the referred user satisfies the eligibility requirements specified by Terminal.\n\nSelf-referrals.\n\nFake Accounts.\n\nDuplicate Accounts.\n\nAny fraudulent referral activity.\n\nTerminal reserves the right to reject, cancel, or reverse Referral Points if any violation of this Policy or the Platform\'s Terms and Conditions is detected.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PROGRAM DETAILS',
          style: TextStyle(
            color: cyan,
            fontSize: 12,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Referral Rules',
          style: TextStyle(
            color: text,
            fontSize: 25,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 25),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 650;
            final spacing = 14.0;
            final width = wide
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: rules.asMap().entries.map((entry) {
                final index = entry.key;
                final rule = entry.value;

                return SizedBox(
                  width: width,
                  child: _ruleCard(
                    '${(index + 1).toString().padLeft(2, '0')}',
                    rule.$1,
                    rule.$2,
                    card,
                    border,
                    text,
                    muted,
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _ruleCard(
      String number,
      String title,
      String description,
      Color card,
      Color border,
      Color text,
      Color muted,
      ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cyan.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                color: cyan,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: text,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  style: TextStyle(
                    color: muted,
                    fontSize: 13,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsCard(Color text, Color border) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: const Text(
        'Terms & Conditions here  →',
        style: TextStyle(
          color: AppColors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _sectionHeading(
      String label,
      String title,
      String? description,
      Color text,
      Color muted, {
        bool centered = true,
      }) {
    return Column(
      crossAxisAlignment:
      centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: cyan,
            fontSize: 12,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: text,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ],
      ],
    );
  }

  Widget _iconBox(IconData icon, {bool small = false}) {
    final size = small ? 36.0 : 44.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cyan.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        icon,
        color: cyan,
        size: small ? 18 : 21,
      ),
    );
  }
}
