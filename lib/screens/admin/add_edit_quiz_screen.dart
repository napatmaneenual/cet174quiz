import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

// A simple data model for a question
class Question {
  String questionText;
  List<String> options;
  int correctOptionIndex;

  Question({
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'questionText': questionText,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
    };
  }
}

class AddEditQuizScreen extends StatefulWidget {
  final DocumentSnapshot? quizDoc; // If null, it's a new quiz

  const AddEditQuizScreen({super.key, this.quizDoc});

  @override
  State<AddEditQuizScreen> createState() => _AddEditQuizScreenState();
}

class _AddEditQuizScreenState extends State<AddEditQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  List<Question> _questions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.quizDoc != null) {
      // If editing, populate the fields
      var data = widget.quizDoc!.data() as Map<String, dynamic>;
      _titleController.text = data['title'] ?? '';
      _descriptionController.text = data['description'] ?? '';
      _durationController.text = (data['durationMinutes'] ?? 0).toString();
      _fetchQuestions();
    }
  }

  Future<void> _fetchQuestions() async {
    setState(() => _isLoading = true);
    var questionSnapshot =
        await widget.quizDoc!.reference.collection('questions').get();
    setState(() {
      _questions = questionSnapshot.docs.map((doc) {
        var data = doc.data();
        return Question(
          questionText: data['questionText'],
          options: List<String>.from(data['options']),
          correctOptionIndex: data['correctOptionIndex'],
        );
      }).toList();
      _isLoading = false;
    });
  }

  // --- Helper for consistent input styling ---
  InputDecoration _modernInputDecoration(
      {required String labelText, IconData? icon}) {
    return InputDecoration(
      labelText: labelText,
      prefixIcon: icon != null ? Icon(icon) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
      filled: true,
      fillColor: Colors.grey[100],
    );
  }
  // ------------------------------------------

  void _addOrEditQuestion({Question? question, int? index}) {
    final questionTextCtrl =
        TextEditingController(text: question?.questionText ?? '');

    final optionCtrls = List.generate(4, (i) {
      String initialText = '';
      if (question != null && question.options.length > i) {
        initialText = question.options[i];
      }
      return TextEditingController(text: initialText);
    });

    int correctOption = question?.correctOptionIndex ?? 0;

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context); // Get theme for dialog
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(question == null ? 'Add Question' : 'Edit Question'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: questionTextCtrl,
                      decoration: _modernInputDecoration(
                        labelText: 'Question',
                        icon: Icons.help_outline,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(4, (i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            Radio<int>(
                              value: i,
                              groupValue: correctOption,
                              onChanged: (value) =>
                                  setDialogState(() => correctOption = value!),
                              activeColor: theme.colorScheme.primary, // Styled radio
                            ),
                            Expanded(
                              child: TextField(
                                controller: optionCtrls[i],
                                decoration: _modernInputDecoration(
                                  labelText: 'Option ${i + 1}',
                                  // Highlight the correct option
                                  icon: i == correctOption
                                      ? Icons.check_circle_outline
                                      : Icons.radio_button_unchecked,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    final newQuestion = Question(
                      questionText: questionTextCtrl.text,
                      options: optionCtrls.map((ctrl) => ctrl.text).toList(),
                      correctOptionIndex: correctOption,
                    );
                    setState(() {
                      if (index != null) {
                        _questions[index] = newQuestion;
                      } else {
                        _questions.add(newQuestion);
                      }
                    });
                    Navigator.pop(context);
                  },
                  // Styled Save button in dialog
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveQuiz() async {
    if (!_formKey.currentState!.validate() || _questions.isEmpty) {
      Fluttertoast.showToast(
          msg: "Please fill all fields and add at least one question.");
      return;
    }

    setState(() => _isLoading = true);
    final collection = FirebaseFirestore.instance.collection('quizzes');

    try {
      final quizData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'durationMinutes': int.tryParse(_durationController.text) ?? 0,
        'questionCount': _questions.length,
      };

      DocumentReference quizRef;
      if (widget.quizDoc == null) {
        // Create new quiz
        quizRef = await collection.add(quizData);
      } else {
        // Update existing quiz
        quizRef = widget.quizDoc!.reference;
        await quizRef.update(quizData);
      }

      // Batch write questions
      WriteBatch batch = FirebaseFirestore.instance.batch();
      var questionsCollection = quizRef.collection('questions');

      // Optional: clear old questions before adding new ones
      var oldQuestions = await questionsCollection.get();
      for (var doc in oldQuestions.docs) {
        batch.delete(doc.reference);
      }

      // Add all current questions
      for (var question in _questions) {
        batch.set(questionsCollection.doc(), question.toMap());
      }

      await batch.commit();

      Fluttertoast.showToast(msg: "Quiz saved successfully!");
      if (mounted) Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(msg: "Error saving quiz: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizDoc == null ? 'Add Quiz' : 'Edit Quiz'),
        actions: [
          // Styled "Save" button in AppBar with loading state
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: _isLoading ? null : _saveQuiz,
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
                disabledForegroundColor: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.5),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    )
                  : const Text('Save', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: _modernInputDecoration(
                        labelText: 'Title',
                        icon: Icons.title,
                      ),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: _modernInputDecoration(
                        labelText: 'Description',
                        icon: Icons.description_outlined,
                      ),
                      minLines: 2,
                      maxLines: 4,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _durationController,
                      decoration: _modernInputDecoration(
                        labelText: 'Duration (minutes)',
                        icon: Icons.timer_outlined,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Questions',
                            style: textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        // Modern filled tonal button
                        IconButton.filledTonal(
                          icon: const Icon(Icons.add),
                          onPressed: () => _addOrEditQuestion(),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    _questions.isEmpty
                        ? // Improved Empty State
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40.0),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.list_alt_rounded,
                                      size: 60, color: Colors.grey[400]),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No questions added yet.',
                                    style: textTheme.titleMedium!
                                        .copyWith(color: Colors.grey[600]),
                                  ),
                                  Text( // <-- FINAL FIX HERE (REMOVED CONST)
                                    'Click the '+' button to add one.',
                                    style: textTheme.bodyMedium!
                                        .copyWith(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _questions.length,
                            itemBuilder: (context, index) {
                              return Card(
                                elevation: 2,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 6.0),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                child: ListTile(
                                  // Add question number
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        theme.colorScheme.primaryContainer,
                                    foregroundColor:
                                        theme.colorScheme.onPrimaryContainer,
                                    child: Text('${index + 1}'),
                                  ),
                                  title: Text(
                                    _questions[index].questionText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.edit_outlined,
                                            color: theme.colorScheme.primary),
                                        onPressed: () => _addOrEditQuestion(
                                            question: _questions[index],
                                            index: index),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.delete_outline,
                                            color: theme.colorScheme.error),
                                        onPressed: () => setState(
                                            () => _questions.removeAt(index)),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}