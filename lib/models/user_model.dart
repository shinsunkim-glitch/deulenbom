import 'package:flutter/material.dart';
import '../core/app_theme.dart';

enum UserId { mom, dad, son, dau }

class UserModel {
  final UserId id;
  final String name;
  final String initial;
  final String emoji;
  final Color color;

  const UserModel({
    required this.id,
    required this.name,
    required this.initial,
    required this.emoji,
    required this.color,
  });

  static const Map<UserId, UserModel> all = {
    UserId.mom: UserModel(
      id: UserId.mom,
      name: '김신선',
      initial: '김',
      emoji: '🌿',
      color: AppColors.mom,
    ),
    UserId.dad: UserModel(
      id: UserId.dad,
      name: '노우선',
      initial: '노',
      emoji: '🌲',
      color: AppColors.dad,
    ),
    UserId.son: UserModel(
      id: UserId.son,
      name: '뚜리',
      initial: '뚜',
      emoji: '🌾',
      color: AppColors.son,
    ),
    UserId.dau: UserModel(
      id: UserId.dau,
      name: '뽀미',
      initial: '뽀',
      emoji: '🌸',
      color: AppColors.dau,
    ),
  };

  static UserModel get(UserId id) => all[id]!;

  static UserId? fromEmail(String email) {
    const emailMap = {
      'soyo.offcl@gmail.com': UserId.mom,
      'nohdeul0510@gmail.com': UserId.son,
      // 나중에 추가
      // '노우선이메일@gmail.com': UserId.dad,
      // '뽀미이메일@gmail.com': UserId.dau,
    };
    return emailMap[email];
  }
}
