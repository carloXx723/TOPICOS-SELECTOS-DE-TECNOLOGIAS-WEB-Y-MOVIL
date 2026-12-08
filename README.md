# Carlos Alberto Gonzalez Sosa

Repositorio para alojar las evidencias de trabajo de la materia TOPICOS SELECTOS DE TECNOLOGIAS WEB Y MOVIL

### Practica 2 - Lenguajes, paradigmas y patrones de diseño

| Tecnología | Tipo | Paradigma Principal | Patrón Principal (Diseño / Arquitectura) |
|---|---|---|---|
| Ruby on Rails | Framework (Ruby) | Orientado a Objetos | MVC (Modelo-Vista-Controlador), Active Record |
| Django | Framework (Python) | Orientado a Objetos | MVT (Modelo-Vista-Plantilla) |
| Angular | Framework (TypeScript) | Reactivo / Orientado a Objetos | MVVM, Inyección de Dependencias (IoC) |
| React | Biblioteca/Framework (JS) | Declarativo / Funcional | Flux (Estado unidireccional), Observer |
| Spring Boot | Framework (Java) | Orientado a Objetos | MVC, Singleton, Factory |
| Laravel | Framework (PHP) | Orientado a Objetos | MVC, Facade, Active Record |
| Flutter | Framework (Dart) | Declarativo / Reactivo | BLoC (Business Logic Component), Provider |
| Vue.js | Framework (JavaScript) | Reactivo / Declarativo | MVVM (Modelo-Vista-Modelo de Vista) |
| ASP.NET Core | Framework (C#) | Orientado a Objetos | MVC, Repositorio, Inyección de Dependencias |
| Express.js | Framework (Node.js) | Orientado a Eventos | Middleware, MVC (estructuralmente adaptado) |
| Java | Lenguaje | Orientado a Objetos (OOP) | Patrones GoF (Factory, Singleton, Builder) |
| Go (Golang) | Lenguaje | Concurrente / Estructurado | Worker Pool, CSP (Canales para concurrencia) |
| Rust | Lenguaje | Multiparadigma / Sistemas | RAII (Resource Acquisition Is Initialization) |
| Swift | Lenguaje | Orientado a Protocolos (POP) | Delegate (Delegación), MVVM |
| Haskell | Lenguaje | Funcional Puro | Monad, Functor (Patrones matemáticos) |
| Erlang | Lenguaje | Funcional / Concurrente | Modelo de Actores |
| C# | Lenguaje | Orientado a Objetos | MVVM (en interfaces UI), Unit of Work |
| Python | Lenguaje | Multiparadigma (OOP, Imperativo) | Decorator, Iterator, Generator |
| Elixir | Lenguaje | Funcional / Concurrente | Modelo de Actores (OTP), Supervisor |
| Scala | Lenguaje | Funcional / Orientado a Objetos | Cake Pattern, Modelo de Actores |

## Descripción de Paradigmas

### Orientado a Objetos (OOP)
Paradigma que organiza el código en objetos con propiedades y métodos. Promueve la reutilización, encapsulación y herencia. Usado en Java, C#, Python, Ruby, PHP.

### Funcional
Enfatiza la composición de funciones puras y evita cambios de estado. Promueve inmutabilidad y efectos secundarios mínimos. Usado en Haskell, Lisp, Erlang, Elixir.

### Declarativo
Define el "qué" en lugar del "cómo". El programador especifica el resultado deseado sin detallar los pasos. Usado en React, Vue.js, SQL.

### Concurrente / Eventos
Permite ejecutar múltiples operaciones simultáneamente. Usa modelos como actores, CSP o callbacks. Usado en Go, Erlang, Elixir, Node.js.

## Descripción de Patrones de Diseño

### MVC (Modelo-Vista-Controlador)
Separa la aplicación en tres capas: Modelo (datos), Vista (presentación) y Controlador (lógica). Promueve separación de responsabilidades.

### MVVM (Modelo-Vista-Modelo de Vista)
Similar a MVC pero con un ViewModel que maneja la lógica de presentación. Usado frecuentemente en interfaces reactivas.

### Inyección de Dependencias (IoC)
Proporciona dependencias desde el exterior en lugar de que las clases las creen. Mejora testabilidad y flexibilidad.

### Patrones GoF (Gang of Four)
Incluyen Factory, Singleton, Builder, Adapter, Observer, etc. Soluciones reutilizables para problemas de diseño comunes.

### Modelo de Actores
Cada actor es una entidad autónoma que procesa mensajes. Facilita concurrencia y distribución. Usado en Erlang, Elixir, Akka.

### Provider Pattern
Proporciona datos a múltiples widgets/componentes sin pasar props. Usado en Flutter y arquitecturas reactivas.

### CSP (Communicating Sequential Processes)
Comunicación entre procesos mediante canales. Usado en Go y lenguajes concurrentes.

## Lenguajes que No Requieren Patrones de Diseño Tradicionales

### Lenguajes Funcionales Puros (Haskell)
**¿Por qué no los necesitan?**
- El sistema de tipos previene muchas clases de errores
- Las funciones puras y la inmutabilidad eliminan la necesidad de Singleton, Observer, etc.
- Los Monads resuelven problemas que en OOP requieren patrones complejos

**Ventajas:**
- Código más seguro y predecible
- Menos bugs relacionados con estado compartido
- Mantenibilidad mejorada gracias a la seguridad de tipos

**Desventajas:**
- Curva de aprendizaje muy pronunciada
- Menos comunidad y librerías disponibles
- Difícil de adoptar en equipos grandes

### Lenguajes Minimalistas (Go)
**¿Por qué no los necesitan?**
- Filosofía "menos es más": no permite herencia, géneros excesivos
- Interfaces implícitas y composición sobre herencia
- Concurrencia nativa mediante goroutines y canales

**Ventajas:**
- Código simple, directo y fácil de entender
- Menos abstracción innecesaria
- Mejor rendimiento y eficiencia
- Compila rápidamente a binarios

**Desventajas:**
- Menos flexibilidad para problemas complejos
- Puede llevar a repetición de código (DRY violation)
- Funcionalidades limitadas deliberadamente

### Lenguajes de Sistemas Moderna (Rust)
**¿Por qué no los necesitan?**
- Sistema de ownership y borrowing previene clases enteras de bugs
- Type system muy fuerte eliminan la necesidad de algunos patrones
- Traits como interfaz (similar a Go)

**Ventajas:**
- Seguridad de memoria sin garbage collector
- Concurrencia segura sin race conditions
- Performance superior
- Errores detectados en compilación

**Desventajas:**
- Compilador muy estricto y difícil de complacer
- Tiempo de desarrollo inicial más largo
- Sintaxis compleja y difícil de aprender

### Dinámicos/Interpretados (Python, Ruby)
**¿Por qué pueden evitarlos?**
- Duck typing permite flexibilidad sin patrones complejos
- Decoradores y metaprogramación resuelven problemas elegantemente
- Métodos mágicos permiten comportamiento customizado

**Ventajas:**
- Desarrollo rápido y flexible
- Menos ceremonial y boilerplate
- Ideal para prototipado

**Desventajas:**
- Errores solo en tiempo de ejecución
- Performance limitado
- Difícil mantener en proyectos grandes sin disciplina
- Falta de seguridad de tipos

### Multiparadigma Equilibrados (JavaScript/TypeScript)
**¿Por qué tienen flexibilidad?**
- Pueden usar OOP, Funcional o Reactivo según necesidad
- Prototipos y closures permiten patrones alternativos
- TypeScript añade seguridad sin obligar patrones rígidos

**Ventajas:**
- Altamente adaptable a diferentes necesidades
- Gran ecosistema y comunidad
- Permite evolución gradual de código
- TypeScript da seguridad de tipos opcional

**Desventajas:**
- Demasiadas formas de hacer lo mismo
- Requiere experiencia para elegir bien
- Inconsistencia en proyectos grandes
- Puede llevar a arquitecturas confusas

## Conclusión

**Lenguaje vs. Patrones:**
- Los lenguajes diseñados bien pueden eliminar la necesidad de ciertos patrones
- Los paradigmas funcionales y de sistemas moderno requieren menos patrones GoF
- Lenguajes dinámicos/interpretados ganan flexibilidad pero pierden seguridad
- La elección del lenguaje define las restricciones y posibilidades de diseño

##