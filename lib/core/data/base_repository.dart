import 'package:supabase_flutter/supabase_flutter.dart';

/// Una clase base abstracta para repositorios que interactúan con Supabase.
/// Esto permite que la aplicación sea escalable al reutilizar lógica común.
abstract class BaseRepository<T> {
  final SupabaseClient supabase = Supabase.instance.client;
  final String tableName;

  BaseRepository(this.tableName);

  /// Obtener todos los registros de la tabla
  Future<List<Map<String, dynamic>>> getAll() async {
    final response = await supabase.from(tableName).select();
    return List<Map<String, dynamic>>.from(response);
  }

  /// Obtener un registro por ID
  Future<Map<String, dynamic>?> getById(String id) async {
    final response = await supabase.from(tableName).select().eq('id', id).single();
    return response;
  }

  /// Insertar o actualizar un registro
  Future<void> upsert(Map<String, dynamic> data) async {
    await supabase.from(tableName).upsert(data);
  }

  /// Eliminar un registro
  Future<void> delete(String id) async {
    await supabase.from(tableName).delete().eq('id', id);
  }

  /// Método para convertir de Map a Modelo (debe ser implementado por subclases)
  T fromMap(Map<String, dynamic> map);

  /// Método para convertir de Modelo a Map (debe ser implementado por subclases)
  Map<String, dynamic> toMap(T item);
}
