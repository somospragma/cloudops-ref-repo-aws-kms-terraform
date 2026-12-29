# Changelog

Todos los cambios notables en este proyecto serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-08-21
### Added
- Campos opcionales `key_usage` y `customer_master_key_spec` en `kms_config` para crear llaves asimétricas de firma (`SIGN_VERIFY`). Por defecto siguen siendo `ENCRYPT_DECRYPT` y `SYMMETRIC_DEFAULT`, así que las llaves existentes no cambian.
### Changed
- La validación de rotación ahora exige rotación habilitada solo en llaves simétricas; las asimétricas deben declararla en `false` (AWS no la admite).
## [1.0.1] - 2024-12-19

### Added
- 📄 Archivo `sample/locals.tf` para cumplir con PC-IAC-001

### Fixed
- 🐛 Outputs en `sample/outputs.tf` ahora están activos y funcionales
- 🐛 Cumplimiento 100% con PC-IAC-001 (18/18 archivos obligatorios)
- 🐛 Cumplimiento 100% con PC-IAC-026 (sample funcional completo)

### Changed
- 📝 Actualizado `sample/outputs.tf` con outputs específicos para Secrets Manager

## [1.0.0] - 2023-06-15

### Añadido
- Implementación inicial del módulo AWS KMS
- Soporte para crear múltiples claves KMS con una sola configuración
- Políticas de acceso personalizables con soporte para condiciones
- Rotación automática de claves habilitada por defecto
- Nomenclatura estandarizada para claves y alias
- Sistema de etiquetado completo y personalizable
- Validaciones para garantizar configuraciones seguras
- Ejemplo de implementación para Secrets Manager con privilegio mínimo
- Documentación completa siguiendo estándares de módulos de referencia
