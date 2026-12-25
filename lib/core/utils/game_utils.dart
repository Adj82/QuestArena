// WHAT THIS FILE DOES:
// Utility functions for game logic.

import 'dart:math';
import 'dart:convert';
import '../../data/models/match_history_model.dart';

class GameUtils {
  static const _htmlEntities = {
    'quot': '"', 'apos': "'", 'lt': '<', 'gt': '>', 'nbsp': ' ', 'shy': '',
    'rsquo': "'", 'lsquo': "'", 'ldquo': '"', 'rdquo': '"',
    'hellip': '...', 'ndash': '–', 'mdash': '—', 'deg': '°', 'pi': 'π',
    'aacute': 'á', 'eacute': 'é', 'iacute': 'í', 'oacute': 'ó', 'uacute': 'ú',
    'Aacute': 'Á', 'Eacute': 'É', 'Iacute': 'Í', 'Oacute': 'Ó', 'Uacute': 'Ú',
    'agrave': 'à', 'egrave': 'è', 'igrave': 'ì', 'ograve': 'ò', 'ugrave': 'ù',
    'acirc': 'â', 'ecirc': 'ê', 'icirc': 'î', 'ocirc': 'ô', 'ucirc': 'û',
    'auml': 'ä', 'euml': 'ë', 'iuml': 'ï', 'ouml': 'ö', 'uuml': 'ü',
    'Auml': 'Ä', 'Ouml': 'Ö', 'Uuml': 'Ü', 'szlig': 'ß',
    'atilde': 'ã', 'otilde': 'õ', 'ntilde': 'ñ', 'Ntilde': 'Ñ',
    'aring': 'å', 'Aring': 'Å', 'aelig': 'æ', 'oslash': 'ø', 'Oslash': 'Ø',
    'ccedil': 'ç', 'Ccedil': 'Ç', 'amp': '&',
  };

  // Turns HTML codes from the Open Trivia Database into the letters they stand
  // for, e.g. "Beyonc&eacute;" and "Who&#039;s". Unknown codes are left alone.
  static String decodeHtmlEntities(String text) {
    return text.replaceAllMapped(RegExp(r'&(#[xX]?)?([0-9a-zA-Z]+);'), (match) {
      final marker = match[1], code = match[2]!;
      if (marker == null) return _htmlEntities[code] ?? match[0]!;
      final number = int.tryParse(code, radix: marker.length == 2 ? 16 : 10);
      return number == null || number > 0x10FFFF ? match[0]! : String.fromCharCode(number);
    });
  }

  // Generates a unique ID for a question based on its text
  static String generateQuestionId(String question) {
    final clean = question.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
    final bytes = utf8.encode(clean);
    return base64Encode(bytes).replaceAll('=', '').substring(0, min(28, base64Encode(bytes).length));
  }

  // Generates a random 6-character code for joining a private room
  static String generateRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // Removed confusing chars like O, 0, I, 1
    return List.generate(6, (index) => chars[Random().nextInt(chars.length)]).join();
  }

  // Calculates daily play streak from match history
  static int calculateDailyStreak(List<MatchModel> history) {
    if (history.isEmpty) return 0;

    // Get unique days played, sorted descending
    final dates = history.map((m) {
      final d = m.timestamp.toLocal();
      return DateTime(d.year, d.month, d.day);
    }).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    if (dates.isEmpty) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // If the most recent play wasn't today or yesterday, streak is broken
    // We use !isAfter(yesterday.subtract(1ms)) to include yesterday exactly
    if (dates.first.isBefore(yesterday)) {
      return 0;
    }

    int streak = 1;
    for (int i = 0; i < dates.length - 1; i++) {
      // Check if dates[i] and dates[i+1] are consecutive days
      final diff = dates[i].difference(dates[i+1]).inDays;
      if (diff == 1) {
        streak++;
      } else if (diff > 1) {
        // Gap found, streak ends here
        break;
      }
      // if diff == 0, it's the same day, continue
    }

    return streak;
  }

  // Emergency Fallback questions in case Cloud Function fails
  static List<Map<String, dynamic>> getFallbackQuestions() {
    final questions = [
      {
        'question': 'Which planet is known as the Red Planet?',
        'correct_answer': 'Mars',
        'incorrect_answers': ['Venus', 'Jupiter', 'Saturn'],
      },
      {
        'question': 'What is the capital of France?',
        'correct_answer': 'Paris',
        'incorrect_answers': ['London', 'Berlin', 'Madrid'],
      },
      {
        'question': 'Which is the largest ocean on Earth?',
        'correct_answer': 'Pacific Ocean',
        'incorrect_answers': ['Atlantic Ocean', 'Indian Ocean', 'Arctic Ocean'],
      },
      {
        'question': 'Who painted the Mona Lisa?',
        'correct_answer': 'Leonardo da Vinci',
        'incorrect_answers': ['Pablo Picasso', 'Vincent van Gogh', 'Claude Monet'],
      },
      {
        'question': 'What is the chemical symbol for gold?',
        'correct_answer': 'Au',
        'incorrect_answers': ['Ag', 'Fe', 'Cu'],
      },
      {
        'question': 'Which country is home to the kangaroo?',
        'correct_answer': 'Australia',
        'incorrect_answers': ['South Africa', 'Brazil', 'India'],
      },
      {
        'question': 'What is the hardest natural substance on Earth?',
        'correct_answer': 'Diamond',
        'incorrect_answers': ['Gold', 'Iron', 'Quartz'],
      },
      {
        'question': 'Which element has the atomic number 1?',
        'correct_answer': 'Hydrogen',
        'incorrect_answers': ['Helium', 'Oxygen', 'Carbon'],
      },
      {
        'question': 'What is the smallest prime number?',
        'correct_answer': '2',
        'incorrect_answers': ['1', '3', '5'],
      },
      {
        'question': 'In which year did the Titanic sink?',
        'correct_answer': '1912',
        'incorrect_answers': ['1905', '1920', '1915'],
      },
      {
        'question': 'Which language is used for Android development?',
        'correct_answer': 'Kotlin',
        'incorrect_answers': ['Swift', 'Ruby', 'PHP'],
      },
      {
        'question': 'What is the capital of Japan?',
        'correct_answer': 'Tokyo',
        'incorrect_answers': ['Kyoto', 'Osaka', 'Seoul'],
      },
    ];
    return (questions..shuffle()).toList();
  }
}
