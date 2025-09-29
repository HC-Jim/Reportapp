import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> iniciocliente() async {
  // Reemplaza con tu URL y clave anónima de Supabase
  await Supabase.initialize(
    url: 'https://pbmzbmulgqdrrswxdreq.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBibXpibXVsZ3FkcnJzd3hkcmVxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc0NzcyOTEsImV4cCI6MjA3MzA1MzI5MX0.KMNRNLPGSVlO5F3W_XlVFt4xpwZs8yGuQoTE3nT-oEg',
  );
}