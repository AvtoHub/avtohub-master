import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const _faqs = [
    (
      'Как начать принимать заявки?',
      'Убедитесь, что ваш аккаунт верифицирован. После этого перейдите на главный экран и нажмите переключатель "Оффлайн" → "Онлайн". Заявки начнут поступать автоматически.'
    ),
    (
      'Как рассчитывается моя оплата?',
      'Мы берём 15% комиссию от стоимости каждой заявки. Оставшиеся 85% начисляются на ваш баланс в течение 24 часов после завершения заявки.'
    ),
    (
      'Что будет если я отменю заявку?',
      'Частые отмены негативно влияют на ваш рейтинг и могут привести к ограничению аккаунта. Старайтесь принимать только те заявки, которые вы можете выполнить.'
    ),
    (
      'Как повысить свой рейтинг?',
      'Выполняйте заявки качественно и вовремя, вежливо общайтесь с клиентами, не отменяйте принятые заявки, отвечайте на сообщения быстро.'
    ),
    (
      'Когда я получу деньги?',
      'Средства накапливаются на вашем балансе. Вы можете запросить выплату в разделе "Заработок". Выплата производится в течение 1-3 рабочих дней.'
    ),
    (
      'Что такое зона работы?',
      'Зона работы — радиус (по умолчанию 15 км) вокруг вашей текущей позиции, в котором вы получаете заявки. Вы можете изменить её в профиле.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.support, style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, size: 20.r),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact support
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.support_agent_rounded,
                      size: 32.r, color: AppColors.textOnPrimary),
                  12.verticalSpace,
                  Text(
                    'Нужна помощь?',
                    style: AppTextStyles.headlineMedium
                        .copyWith(color: AppColors.textOnPrimary),
                  ),
                  8.verticalSpace,
                  Text(
                    'Напишите нам или позвоните — мы на связи 24/7',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textOnPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                  16.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: _ContactButton(
                          icon: Icons.telegram,
                          label: 'Telegram',
                          onTap: () => _launch('https://t.me/avtohub_support'),
                          color: Colors.white,
                          bgColor: Colors.white24,
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: _ContactButton(
                          icon: Icons.phone_rounded,
                          label: '+998 71 200 00 00',
                          onTap: () => _launch('tel:+998712000000'),
                          color: Colors.white,
                          bgColor: Colors.white24,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            24.verticalSpace,

            Text(AppStrings.faq, style: AppTextStyles.headlineSmall),
            12.verticalSpace,

            ..._faqs.map((faq) => _FaqCard(
                  question: faq.$1,
                  answer: faq.$2,
                )),

            24.verticalSpace,
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColors.lightBg,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.rules,
                      style: AppTextStyles.labelLarge),
                  8.verticalSpace,
                  Text(
                    'Ознакомьтесь с правилами работы на платформе AvtoHub для мастеров',
                    style: AppTextStyles.bodySmall,
                  ),
                  12.verticalSpace,
                  GestureDetector(
                    onTap: () => _launch('https://avtohub.uz/provider-rules'),
                    child: Text(
                      'Открыть правила →',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color bgColor;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18.r, color: color),
            8.horizontalSpace,
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                    color: color, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqCard extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqCard({required this.question, required this.answer});

  @override
  State<_FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<_FaqCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color:
              _expanded ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(widget.question,
                          style: AppTextStyles.labelLarge),
                    ),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 22.r,
                      color: AppColors.textTertiary,
                    ),
                  ],
                ),
                if (_expanded) ...[
                  12.verticalSpace,
                  Text(
                    widget.answer,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
