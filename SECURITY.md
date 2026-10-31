# Seguridad

DC-Linux 1.0 es una compilación experimental. Prueba primero en una VM o en un equipo de prueba, mantén respaldos y no asumas que se ha realizado una auditoría de seguridad de todos los paquetes y aplicaciones.

## Integridad no es una firma de autor

Los SHA-256 y el manifiesto permiten detectar corrupción o diferencias frente al artefacto publicado. Esta entrega no incluye una firma criptográfica de autor ni una clave de firma publicada; un hash coincidente no prueba ausencia de vulnerabilidades.

Descarga únicamente desde el repo privado autorizado y conserva los avisos originales. No desactives sandboxes ni cambies permisos de sistema para silenciar errores sin comprender el efecto.

## Comunicar un problema

Para vulnerabilidades, credenciales expuestas o datos personales, contacta a la persona propietaria por un canal privado ya acordado. No pegues secretos en issues, commits, capturas ni logs. Para fallos no sensibles puedes abrir un issue privado del repo con pasos de reproducción y el checksum del build.

Los problemas en un componente de terceros pueden requerir reporte al proyecto original. No se promete un plazo de respuesta ni un ciclo de actualizaciones de seguridad para esta remasterización.
