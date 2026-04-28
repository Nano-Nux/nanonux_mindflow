import 'package:objectbox/objectbox.dart';

@Entity()
class MemoryVector {
  @Id()
  int id;

  String text;
  
  @Property(type: PropertyType.floatVector)
  List<double> embedding;
  
  String conversationId;
  
  @Property(type: PropertyType.date)
  DateTime timestamp;

  MemoryVector({
    this.id = 0,
    required this.text,
    required this.embedding,
    required this.conversationId,
    required this.timestamp,
  });
}
