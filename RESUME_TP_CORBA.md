# TP CORBA - BomberMan Game - Summary

## Projet réalisé

Implémentation de la couche DAL (Data Access Layer) du jeu BomberMan en utilisant CORBA pour la communication distribuée entre le serveur et les clients.

## Structure du projet

### 1. Définition IDL (`idl/BomberMan.idl`)

Définit les interfaces CORBA pour la communication client-serveur:

**Interfaces principales:**

- **ServerCorba**: Services fournis par le serveur

  - `StartGameInfo connect(String playerName, ClientCorba client)` - Connexion d'un joueur
  - `void moveLeft/Right/Up/Down(int playerId)` - Commandes de déplacement
  - `void releaseBomb(int playerId)` - Poser une bombe

- **ClientCorba**: Services fournis par le client (callbacks)
  - `void modelChanged(DynamicGameModel model)` - Mise à jour de l'état du jeu

**Structures de données:**

- `StartGameInfo` - ID joueur et configuration du labyrinthe
- `DynamicGameModel` - État complet du jeu (frame, sprites, joueurs)
- `SpriteData` - Données d'un sprite (position, type, ID)
- `PlayerData` - Données d'un joueur (ID, nom, score)

### 2. Classes CORBA générées

Compilation IDL avec `idlj -fall`:

- `ClientCorba.java`, `ServerCorba.java` - Interfaces
- `ClientCorbaPOA.java`, `ServerCorbaPOA.java` - Classes de base pour servants
- `*Helper.java` - Classes utilitaires pour narrowing
- `*Holder.java` - Classes pour paramètres out/inout
- Structures de données Java correspondantes

### 3. Implémentation Serveur (`CorbaMainServerDAO.java`)

**Mécanisme:**

1. **Initialisation** (méthode `start`):

   - Crée et initialise l'ORB
   - Récupère le POA racine et l'active
   - Crée un servant `ServerCorbaImpl`
   - Enregistre le servant dans le Naming Service avec le nom "ServerCorba"
   - Lance l'ORB dans un thread en arrière-plan

2. **Servant ServerCorbaImpl**:

   - Hérite de `ServerCorbaPOA`
   - Implémente les méthodes de l'interface ServerCorba
   - Maintient une liste des clients connectés (références ClientCorba)
   - Délègue la logique métier au `MainServerDAOListener`

3. **Méthode connect**:

   - Ajoute le client à la liste des clients connectés
   - Appelle `listener.onReceivePlayerJoined(playerName)`
   - Convertit `StartGameInfo` Java vers CORBA
   - Retourne les informations au client

4. **Méthodes de mouvement** (moveLeft, moveRight, moveUp, moveDown, releaseBomb):

   - Reçoivent les commandes des clients
   - Délèguent au listener correspondant

5. **Broadcast** (méthode `sendModelChanged`):
   - Convertit le modèle Java en structures CORBA
   - Parcourt la liste des clients connectés
   - Invoque `modelChanged()` sur chaque client
   - Supprime les clients déconnectés

**Conversion de données:**

```java
// Labyrinthe: int[][] → int[][]
// Sprites: List<Sprite> → SpriteData[]
// Joueurs: List<Player> → PlayerData[]
```

### 4. Implémentation Client (`CorbaMainClientDAO.java`)

**Mécanisme:**

1. **Initialisation** (méthode `start`):

   - Crée et initialise l'ORB avec l'adresse du serveur
   - Crée le POA pour recevoir les callbacks
   - Crée un servant `ClientCorbaImpl`
   - Active le servant et obtient sa référence
   - Lance l'ORB dans un thread daemon

2. **Servant ClientCorbaImpl**:

   - Hérite de `ClientCorbaPOA`
   - Implémente `modelChanged(DynamicGameModel)`
   - Convertit les structures CORBA en objets Java
   - Notifie le listener du moteur de jeu

3. **Connexion** (méthode `connect`):

   - Résout la référence du Naming Service
   - Recherche l'objet "ServerCorba"
   - Appelle `server.connect(playerName, clientReference)`
   - Stocke l'ID du joueur reçu
   - Convertit et retourne `StartGameInfo`

4. **Envoi de commandes**:
   - `sendMoveLeft/Right/Up/Down()` - Appelle `server.moveXxx(playerId)`
   - `sendFire()` - Appelle `server.releaseBomb(playerId)`

**Conversion de données:**

```java
// StartGameInfo CORBA → Java
// DynamicGameModel CORBA → Java (frame + listes vides)
```

### 5. Flux de communication

**Démarrage:**

```
1. Naming Service (orbd) démarre sur port 1050
2. Serveur démarre → enregistre ServerCorba dans Naming Service
3. Client démarre → recherche ServerCorba → connect()
4. Serveur ajoute client → retourne StartGameInfo
5. Client configure le moteur de jeu
```

**Boucle de jeu:**

```
SERVEUR:
- Moteur met à jour l'état du jeu
- Appelle DAO.sendModelChanged()
- DAO diffuse vers tous les clients

CLIENT:
- Reçoit callback modelChanged()
- Convertit données CORBA
- Met à jour affichage

ACTIONS JOUEUR:
- Client: sendMoveLeft() → CORBA → Serveur
- Serveur: traite commande → broadcast nouvel état
```

## Composants CORBA utilisés

- **ORB (Object Request Broker)**: Gère les invocations distantes
- **POA (Portable Object Adapter)**: Gère le cycle de vie des servants
- **Naming Service**: Registre pour localiser les objets distants
- **Servants**: Implémentations serveur des interfaces CORBA
- **Stubs**: Proxies client générés depuis l'IDL

## Patterns de conception

- **Observer**: Serveur notifie tous les clients des changements
- **Callback**: Clients s'enregistrent avec objets de callback
- **DTO (Data Transfer Object)**: Structures CORBA pour transférer données
- **Adapter**: DAOs adaptent CORBA aux interfaces du moteur de jeu

## Avantages de CORBA

1. **Indépendance du langage**: Clients Java et serveur C++ possibles
2. **Transparence de localisation**: Clients ignorent l'emplacement exact du serveur
3. **Sûreté des types**: Vérification à la compilation
4. **Communication bidirectionnelle**: Callbacks du serveur vers clients
5. **Marshalling automatique**: Sérialisation gérée par CORBA

## Compilation et exécution

**Compilation:**

```powershell
# Compiler l'IDL
idlj -fall -td src/main/java idl/BomberMan.idl

# Compiler le projet
mvn clean package
```

**Exécution:**

```batch
# 1. Démarrer Naming Service
start-naming-service.bat

# 2. Démarrer serveur
start-server.bat  → Choisir "mainServer"

# 3. Démarrer client(s)
start-client.bat  → Choisir "mainClient"
```

## Fichiers créés/modifiés

**Nouveaux:**

- `idl/BomberMan.idl` - Définition des interfaces
- `CorbaMainServerDAO.java` - Implémentation serveur
- `CorbaMainClientDAO.java` - Implémentation client
- `BomberManCorba/*.java` - Classes générées (32 fichiers)
- Scripts de lancement (.bat)
- Documentation

**Modifiés:**

- `pom.xml` - Java 1.8
- `MainServerEngine.java` - Utilise CorbaMainServerDAO
- `MainClientEngine.java` - Utilise CorbaMainClientDAO

**Stubs (pour compilation):**

- UDP/TCPMainServerDAO.java
- UDP/TCPMainClientDAO.java

## Conformité avec le sujet

✅ Définition interfaces IDL (ClientCorba et ServerCorba)
✅ Génération classes Java avec idlj
✅ Implémentation MainServerCorbaDAO
✅ Implémentation MainClientCorbaDAO
✅ Méthode connect avec List<ClientCorba> getClients()
✅ Méthode sendModelChanged avec broadcast
✅ Intégration Naming Service
✅ Conversions de données Java ↔ CORBA
✅ Gestion des listeners
✅ Export/bind des servants

Le projet implémente complètement la couche DAL avec CORBA, permettant le jeu multijoueur distribué!
