
import 'package:flutter/material.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  static const Color _blue = Color(0xFF2583F7);
  static const Color _cyan = Colors.blue;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final background = isDark
        ? const Color(0xFF080E1B)
        : const Color(0xFFF5F7FB);

    final cardColor = isDark
        ? const Color(0xFF101A2A)
        : Colors.white;

    final innerColor = isDark
        ? const Color(0xFF111927)
        : const Color(0xFFF8FAFD);

    final borderColor = isDark
        ? const Color(0xFF26374A)
        : const Color(0xFFE1E7F0);

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF172B4D);

    final secondaryColor = isDark
        ? const Color(0xFF9CB4D1)
        : const Color(0xFF718096);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Rewards Hub',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _topUpSection(
              cardColor: cardColor,
              innerColor: innerColor,
              borderColor: borderColor,
              textColor: textColor,
              secondaryColor: secondaryColor,
            ),
            const SizedBox(height: 24),
            _welcomeSection(
              cardColor: cardColor,
              innerColor: innerColor,
              borderColor: borderColor,
              textColor: textColor,
              secondaryColor: secondaryColor,
            ),
            const SizedBox(height: 24),
            _termsSection(
              cardColor: cardColor,
              innerColor: innerColor,
              borderColor: borderColor,
              textColor: textColor,
              secondaryColor: secondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _topUpSection({
    required Color cardColor,
    required Color innerColor,
    required Color borderColor,
    required Color textColor,
    required Color secondaryColor,
  }) {
    return _sectionContainer(
      cardColor: cardColor,
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.card_giftcard,
            label: 'REWARD',
            title: 'TOP-UP REWARD',
            iconColor: _cyan,
            textColor: textColor,
          ),
          const SizedBox(height: 22),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final itemWidth = isWide
                  ? (constraints.maxWidth - 16) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _instructionCard(
                      number: '1',
                      title: 'Complete All Top-Ups',
                      text: 'Complete all ',
                      highlighted: '3 eligible Top-Ups',
                      suffix:
                      ' available with your selected subscription plan to unlock the ',
                      finalHighlight: '4th Top-Up Plan Reward.',
                      innerColor: innerColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      secondaryColor: secondaryColor,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _instructionCard(
                      number: '2',
                      title: 'Unlock Your Reward',
                      text: 'Once Top-Ups ',
                      highlighted: '1, 2, and 3',
                      suffix:
                      ' are successfully completed, your ',
                      finalHighlight:
                      '4th Top-Up will be available FREE',
                      ending: ' as a plan reward.',
                      innerColor: innerColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      secondaryColor: secondaryColor,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: innerColor,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Text(
                  'REWARD PROGRESS',
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 550;
                    final count = isWide ? 4 : 2;
                    final spacing = 12.0;
                    final itemWidth =
                        (constraints.maxWidth - spacing * (count - 1)) /
                            count;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: 12,
                      children: [
                        for (int i = 1; i <= 3; i++)
                          SizedBox(
                            width: itemWidth,
                            child: _progressCard(
                              number: '$i',
                              title: 'Top-Up $i',
                              subtitle: 'Complete',
                              innerColor: cardColor,
                              borderColor: borderColor,
                              textColor: textColor,
                              secondaryColor: secondaryColor,
                            ),
                          ),
                        SizedBox(
                          width: itemWidth,
                          child: _progressCard(
                            isReward: true,
                            title: 'Top-Up 4',
                            subtitle: 'FREE REWARD',
                            innerColor: cardColor,
                            borderColor: borderColor,
                            textColor: textColor,
                            secondaryColor: secondaryColor,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _instructionCard({
    required String number,
    required String title,
    required String text,
    required String highlighted,
    required String suffix,
    String? finalHighlight,
    String ending = '',
    required Color innerColor,
    required Color borderColor,
    required Color textColor,
    required Color secondaryColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: innerColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _numberCircle(number),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: secondaryColor,
                fontSize: 14,
                height: 1.8,
              ),
              children: [
                TextSpan(text: text),
                TextSpan(
                  text: highlighted,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(text: suffix),
                if (finalHighlight != null)
                  TextSpan(
                    text: finalHighlight,
                    style: const TextStyle(
                      color: _cyan,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                TextSpan(text: ending),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressCard({
    String? number,
    required String title,
    required String subtitle,
    required Color innerColor,
    required Color borderColor,
    required Color textColor,
    required Color secondaryColor,
    bool isReward = false,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 118),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: innerColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: isReward ? _cyan.withValues(alpha: 0.5) : borderColor,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isReward
                  ? _cyan
                  : _blue.withValues(alpha: 0.12),
              border: isReward
                  ? null
                  : Border.all(color: _cyan.withValues(alpha: 0.4)),
            ),
            child: Center(
              child: isReward
                  ? const Icon(
                Icons.card_giftcard,
                size: 19,
                color: Color(0xFF071421),
              )
                  : Text(
                number!,
                style: const TextStyle(
                  color: _cyan,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isReward ? _cyan : textColor,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isReward ? textColor : secondaryColor,
              fontSize: 11,
              fontWeight: isReward ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeSection({
    required Color cardColor,
    required Color innerColor,
    required Color borderColor,
    required Color textColor,
    required Color secondaryColor,
  }) {
    return _sectionContainer(
      cardColor: cardColor,
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.account_balance_wallet_outlined,
            label: 'NEW USER BENEFIT',
            title: 'WELCOME OFFER',
            iconColor: const Color(0xFF80A9FF),
            textColor: textColor,
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: innerColor,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _featureIcon(
                  Icons.monetization_on_outlined,
                  const Color(0xFF80A9FF),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXTRA VIRTUAL FUNDS',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 14,
                            height: 1.8,
                          ),
                          children: [
                            const TextSpan(
                              text: 'New users can unlock an additional ',
                            ),
                            TextSpan(
                              text: 'Virtual Fund reward in USDT',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const TextSpan(
                              text:
                              ', with the 4th Top-Up Plan Reward provided up to ',
                            ),
                            const TextSpan(
                              text: '3 times',
                              style: TextStyle(
                                color: Color(0xFF80A9FF),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const TextSpan(
                              text:
                              ', allowing you to continue virtual trading during your active subscription.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final itemWidth = isWide
                  ? (constraints.maxWidth - 16) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _benefitCard(
                      icon: Icons.check_circle_outline,
                      text:
                      'Complete the required Top-Ups under your selected plan to become eligible for the 4th Top-Up Plan Reward and additional Virtual Funds.',
                      innerColor: innerColor,
                      borderColor: borderColor,
                      textColor: secondaryColor,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _benefitCard(
                      icon: Icons.auto_awesome,
                      text:
                      'The additional reward can be used for virtual trading during your active subscription period and is subject to the applicable eligibility criteria.',
                      innerColor: innerColor,
                      borderColor: borderColor,
                      textColor: secondaryColor,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _benefitCard({
    required IconData icon,
    required String text,
    required Color innerColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 150),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: innerColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF80A9FF), size: 21),
          const SizedBox(height: 16),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _termsSection({
    required Color cardColor,
    required Color innerColor,
    required Color borderColor,
    required Color textColor,
    required Color secondaryColor,
  }) {
    const terms = [
      'Top-Ups 1, 2, and 3 must be completed to qualify for the 4th Top-Up Plan Reward.',
      'If any of the first three eligible Top-Ups is not completed, the 4th Top-Up Plan Reward will not be available.',
      'The 4th Top-Up Plan Reward is valid only during the user\'s active subscription period and is subject to the applicable reward terms.',
    ];

    return _sectionContainer(
      cardColor: cardColor,
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.verified_user_outlined,
            label: 'IMPORTANT INFORMATION',
            title: 'Terms & Conditions',
            iconColor: _cyan,
            textColor: textColor,
          ),
          const SizedBox(height: 24),
          ...terms.map(
                (term) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: innerColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: _cyan,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        term,
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 14,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionContainer({
    required Color cardColor,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required String label,
    required String title,
    required Color iconColor,
    required Color textColor,
  }) {
    return Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: iconColor.withValues(alpha: 0.30),
            ),
          ),
          child: Icon(icon, color: iconColor, size: 27),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 12,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _numberCircle(String number) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: _blue.withValues(alpha: 0.13),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        number,
        style: const TextStyle(
          color: _cyan,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _featureIcon(IconData icon, Color color) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}
