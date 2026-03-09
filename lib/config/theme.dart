import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTheme {
  // Couleurs principales bleu/blanc
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color primaryBlueDark = Color(0xFF1976D2);
  static const Color primaryBlueLight = Color(0xFF64B5F6);
  static const Color accentBlue = Color(0xFF03A9F4);
  static const Color white = Color(0xFFFFFFFF);
  static const Color backgroundGrey = Color(0xFFF5F7FA);
  static const Color lightGrey = Color(0xFFE2E8F0);
  static const Color textGrey = Color(0xFF64748B);
  static const Color textDark = Color(0xFF1E293B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.light().textTheme,
      ).copyWith(
        displayLarge: GoogleFonts.poppins(fontSize: 57.sp),
        displayMedium: GoogleFonts.poppins(fontSize: 45.sp),
        displaySmall: GoogleFonts.poppins(fontSize: 36.sp),
        headlineLarge: GoogleFonts.poppins(fontSize: 32.sp),
        headlineMedium: GoogleFonts.poppins(fontSize: 28.sp),
        headlineSmall: GoogleFonts.poppins(fontSize: 24.sp),
        titleLarge: GoogleFonts.poppins(fontSize: 22.sp),
        titleMedium: GoogleFonts.poppins(fontSize: 16.sp),
        titleSmall: GoogleFonts.poppins(fontSize: 14.sp),
        bodyLarge: GoogleFonts.poppins(fontSize: 16.sp),
        bodyMedium: GoogleFonts.poppins(fontSize: 14.sp),
        bodySmall: GoogleFonts.poppins(fontSize: 12.sp),
        labelLarge: GoogleFonts.poppins(fontSize: 14.sp),
        labelMedium: GoogleFonts.poppins(fontSize: 12.sp),
        labelSmall: GoogleFonts.poppins(fontSize: 11.sp),
      ),
      colorScheme: ColorScheme.light(
        primary: primaryBlue,
        primaryContainer: primaryBlueLight,
        secondary: accentBlue,
        surface: white,
        background: backgroundGrey,
        error: const Color(0xFFEF4444),
        onPrimary: white,
        onSecondary: white,
        onSurface: textDark,
        onBackground: textDark,
        onError: white,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundGrey,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: white,
        foregroundColor: textDark,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(color: Colors.grey.shade200, width: 1.w),
        ),
        color: white,
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: primaryBlue, width: 2.w),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Color(0xFFEF4444), width: 2.w),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        labelStyle: const TextStyle(color: textGrey),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: white,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          textStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryBlue,
        foregroundColor: white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade200,
        thickness: 1.h,
        space: 1.h,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme)
          .apply(bodyColor: white, displayColor: white)
          .copyWith(
            displayLarge: GoogleFonts.poppins(fontSize: 57.sp, color: white),
            displayMedium: GoogleFonts.poppins(fontSize: 45.sp, color: white),
            displaySmall: GoogleFonts.poppins(fontSize: 36.sp, color: white),
            headlineLarge: GoogleFonts.poppins(fontSize: 32.sp, color: white),
            headlineMedium: GoogleFonts.poppins(fontSize: 28.sp, color: white),
            headlineSmall: GoogleFonts.poppins(fontSize: 24.sp, color: white),
            titleLarge: GoogleFonts.poppins(fontSize: 22.sp, color: white),
            titleMedium: GoogleFonts.poppins(fontSize: 16.sp, color: white),
            titleSmall: GoogleFonts.poppins(fontSize: 14.sp, color: white),
            bodyLarge: GoogleFonts.poppins(fontSize: 16.sp, color: white),
            bodyMedium: GoogleFonts.poppins(fontSize: 14.sp, color: white),
            bodySmall: GoogleFonts.poppins(fontSize: 12.sp, color: white),
            labelLarge: GoogleFonts.poppins(fontSize: 14.sp, color: white),
            labelMedium: GoogleFonts.poppins(fontSize: 12.sp, color: white),
            labelSmall: GoogleFonts.poppins(fontSize: 11.sp, color: white),
          ),
      colorScheme: ColorScheme.dark(
        primary: primaryBlueLight,
        primaryContainer: primaryBlue,
        secondary: accentBlue,
        surface: const Color(0xFF1E293B),
        background: const Color(0xFF0F172A),
        error: const Color(0xFFEF4444),
        onPrimary: white,
        onSecondary: white,
        onSurface: white,
        onBackground: white,
        onError: white,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: white,
        titleTextStyle: TextStyle(
          color: white,
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        color: const Color(0xFF1E293B),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: primaryBlue, width: 2.w),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
