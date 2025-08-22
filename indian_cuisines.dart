import 'dart:convert';
import 'package:http/http.dart' as http;

// Ollama API endpoint for Android emulator
const llama3ApiUrl = 'http://10.0.2.2:11434/api/chat';
const String llama3ApiKey = '';

const List<String> indianCuisines = [
  'North Indian',
  'South Indian',
  'Gujarati',
  'Rajasthani',
  'Bengali',
  'Punjabi',
  'Mughlai',
  'Goan',
  'Kashmiri',
  'Andhra',
  'Chettinad',
  'Kerala',
  'Assamese',
  'Manipuri',
  'Odisha',
  'Hyderabadi',
];

const Map<String, List<String>> cuisineFoods = {
  'North Indian': [
    'Butter Chicken', 'Paneer Tikka', 'Chole Bhature', 'Dal Makhani', 'Aloo Paratha',
  ],
  'South Indian': [
    'Dosa', 'Idli', 'Sambar', 'Rasam', 'Uttapam',
  ],
  'Gujarati': [
    'Dhokla', 'Thepla', 'Undhiyu', 'Khandvi', 'Handvo',
  ],
  'Rajasthani': [
    'Dal Baati Churma', 'Gatte ki Sabzi', 'Laal Maas', 'Ker Sangri',
  ],
  'Bengali': [
    'Fish Curry', 'Shorshe Ilish', 'Mishti Doi', 'Chingri Malai Curry',
  ],
  'Punjabi': [
    'Sarson da Saag', 'Makki di Roti', 'Amritsari Kulcha', 'Rajma',
  ],
  'Mughlai': [
    'Biryani', 'Korma', 'Nihari', 'Shami Kebab',
  ],
  'Goan': [
    'Goan Fish Curry', 'Prawn Balchao', 'Bebinca',
  ],
  'Kashmiri': [
    'Rogan Josh', 'Gushtaba', 'Yakhni',
  ],
  'Andhra': [
    'Andhra Chicken Curry', 'Pulihora', 'Gongura Pachadi',
  ],
  'Chettinad': [
    'Chettinad Chicken', 'Kuzhi Paniyaram', 'Vellai Paniyaram',
  ],
  'Kerala': [
    'Appam', 'Puttu', 'Kerala Sadya', 'Fish Moilee',
  ],
  'Assamese': [
    'Assam Laksa', 'Masor Tenga', 'Pitha',
  ],
  'Manipuri': [
    'Eromba', 'Singju', 'Chamthong',
  ],
  'Odisha': [
    'Dalma', 'Pakhala Bhata', 'Chhena Poda',
  ],
  'Hyderabadi': [
    'Hyderabadi Biryani', 'Mirchi ka Salan', 'Double ka Meetha',
  ],
};

Future<List<String>> fetchFoodsForCuisine(String cuisine, String query) async {
  try {
    final response = await http.post(
      Uri.parse(llama3ApiUrl),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'llama3',
        'messages': [
          {'role': 'user', 'content': 'List popular foods from the $cuisine cuisine in India that contain "$query" in their name, as a JSON array of strings.'},
        ],
        'max_tokens': 256,
      }),
    );
    if (response.statusCode == 200) {
      final content = jsonDecode(response.body)['choices'][0]['message']['content'];
      return List<String>.from(jsonDecode(content));
    } else {
      print('Failed to fetch foods: \\nStatus: \\${response.statusCode}\\nBody: \\${response.body}');
      throw Exception('Failed to fetch foods');
    }
  } catch (e) {
    print('Error fetching foods: $e');
    rethrow;
  }
}

Future<String> fetchRecipe(String foodName) async {
  final response = await http.post(
    Uri.parse(llama3ApiUrl),
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      "model": "llama3",
      "messages": [
        {
          "role": "user",
          "content": "Give me the ingredients and step-by-step instructions for $foodName. Format the response as markdown with an 'Ingredients' section and an 'Instructions' section."
        }
      ],
      "stream": false
    }),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    // Ollama returns the result in the 'message' field
    return data['message']['content'] ?? 'No recipe found.';
  } else {
    throw Exception('Failed to fetch recipe: \\${response.statusCode}');
  }
}
