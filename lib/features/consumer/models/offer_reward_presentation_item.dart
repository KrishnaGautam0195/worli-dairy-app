import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class OfferPresentationItem {
  final String id;
  final String title;
  final String description;
  final String offerType;
  final String benefitSummary;
  final String terms;
  final String validityPlaceholder;
  final String eligibilityPlaceholder;
  final String applicableInfo;
  final String originalAmountLabel;
  final String discountOrBonusLabel;
  final String payableOrBonusReceivedLabel;
  final String finalSavingsLabel;
  final String exampleTag;
  final IconData icon;

  const OfferPresentationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.offerType,
    required this.benefitSummary,
    required this.terms,
    this.validityPlaceholder = 'Validity period placeholder (server-controlled)',
    this.eligibilityPlaceholder =
        'Eligibility placeholder — confirmed by the server before redemption.',
    required this.applicableInfo,
    required this.originalAmountLabel,
    required this.discountOrBonusLabel,
    required this.payableOrBonusReceivedLabel,
    required this.finalSavingsLabel,
    this.exampleTag = 'Example offer',
    required this.icon,
  });

  static const List<OfferPresentationItem> illustrativeOffers = [
    OfferPresentationItem(
      id: 'offer_first_7_days',
      title: 'First 7 Days at ₹1',
      description:
          'Illustrative introductory subscription example for new dairy subscribers.',
      offerType: 'Subscription Trial Offer',
      benefitSummary: 'First 7 days at ₹1 (illustrative example)',
      terms:
          'Illustrative terms: Intended for eligible first-time subscriptions on selected daily packs. Exact eligibility and trial limits are validated by the server.',
      applicableInfo:
          'Applicable Product: Daily milk subscription plans (placeholder)',
      originalAmountLabel: '₹— (Standard plan amount placeholder)',
      discountOrBonusLabel: 'Introductory trial example (₹1/day)',
      payableOrBonusReceivedLabel: '₹— (Payable preview before checkout)',
      finalSavingsLabel: '₹— (Savings confirmed before payment)',
      icon: Icons.looks_one_outlined,
    ),
    OfferPresentationItem(
      id: 'offer_recharge_bonus',
      title: 'Get ₹100 Bonus on ₹2,000 Recharge',
      description:
          'Illustrative prepaid wallet recharge bonus when topping up ₹2,000.',
      offerType: 'Wallet Recharge Bonus',
      benefitSummary:
          'Get ₹100 bonus credit on a ₹2,000 wallet recharge (illustrative example)',
      terms:
          'Illustrative terms: Qualifying recharge amount ₹2,000; ₹100 bonus credit is subject to server-side offer rules and reflected in the Wallet statement.',
      applicableInfo:
          'Qualifying Recharge: ₹2,000  •  Illustrative Bonus: ₹100',
      originalAmountLabel: '₹2,000 (Example recharge)',
      discountOrBonusLabel: '+ ₹100 (Example bonus credit)',
      payableOrBonusReceivedLabel: '₹2,000 payable / ₹100 bonus received',
      finalSavingsLabel: '₹100 illustrative bonus benefit',
      icon: Icons.account_balance_wallet_outlined,
    ),
    OfferPresentationItem(
      id: 'offer_two_free_days',
      title: '2 Free Days on 30-Day Prepaid Plan',
      description:
          'Illustrative prepaid plan offer granting two bonus delivery days.',
      offerType: 'Prepaid Plan Offer',
      benefitSummary: '2 free days on a 30-day prepaid plan (illustrative example)',
      terms:
          'Illustrative terms: Applies to qualifying 30-day prepaid subscription plans as verified by the server.',
      applicableInfo:
          'Applicable Plan: 30-day prepaid dairy plan (placeholder)',
      originalAmountLabel: '₹— (30-day prepaid plan placeholder)',
      discountOrBonusLabel: '2 free delivery days (Example)',
      payableOrBonusReceivedLabel: '₹— (Visible before payment)',
      finalSavingsLabel: '2 bonus days illustrative benefit',
      icon: Icons.calendar_today_outlined,
    ),
  ];
}

enum MilestoneVisualState {
  locked,
  upcoming,
  earnedPreview,
}

extension MilestoneVisualStateX on MilestoneVisualState {
  String get label {
    switch (this) {
      case MilestoneVisualState.locked:
        return 'Locked (Placeholder)';
      case MilestoneVisualState.upcoming:
        return 'Upcoming (Placeholder)';
      case MilestoneVisualState.earnedPreview:
        return 'Earned State (Preview)';
    }
  }

  Color get color {
    switch (this) {
      case MilestoneVisualState.locked:
        return AppColors.disabled;
      case MilestoneVisualState.upcoming:
        return AppColors.info;
      case MilestoneVisualState.earnedPreview:
        return AppColors.success;
    }
  }

  IconData get icon {
    switch (this) {
      case MilestoneVisualState.locked:
        return Icons.lock_outline_rounded;
      case MilestoneVisualState.upcoming:
        return Icons.upcoming_outlined;
      case MilestoneVisualState.earnedPreview:
        return Icons.verified_outlined;
    }
  }
}

class MilestoneRewardPresentationItem {
  final int days;
  final String title;
  final String rewardExample;
  final MilestoneVisualState defaultPreviewState;
  final IconData rewardIcon;

  const MilestoneRewardPresentationItem({
    required this.days,
    required this.title,
    required this.rewardExample,
    required this.defaultPreviewState,
    required this.rewardIcon,
  });

  static const List<MilestoneRewardPresentationItem> milestones = [
    MilestoneRewardPresentationItem(
      days: 7,
      title: '7-Day Delivery Streak',
      rewardExample: 'Illustrative reward: Streak Badge or Free Curd sample',
      defaultPreviewState: MilestoneVisualState.upcoming,
      rewardIcon: Icons.workspace_premium_outlined,
    ),
    MilestoneRewardPresentationItem(
      days: 30,
      title: '30-Day Delivery Streak',
      rewardExample: 'Illustrative reward: Free Add-on or Wallet Credit',
      defaultPreviewState: MilestoneVisualState.locked,
      rewardIcon: Icons.card_giftcard_rounded,
    ),
    MilestoneRewardPresentationItem(
      days: 90,
      title: '90-Day Delivery Streak',
      rewardExample: 'Illustrative reward: Bonus Wallet Credit & Milestone Badge',
      defaultPreviewState: MilestoneVisualState.locked,
      rewardIcon: Icons.emoji_events_outlined,
    ),
  ];
}
