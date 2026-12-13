# VidyaAI

VidyaAI is a personalized-learning prototype built for Smart India Hackathon 2024. Students practice short quizzes, receive hints, and see how their mastery changes after each answer. Teachers can review attempts, accuracy, and concepts studied across a class.

## How it works

The Flutter student app and React teacher dashboard share a FastAPI backend. SQLite stores the question bank, student profiles, answers, and mastery scores. A rule-based engine adjusts question difficulty using each learner’s score for a concept. Five sample questions cover fractions, algebra, and photosynthesis. For the student app walkthrough, choose **class 6** and practice fractions.

| Directory | Component |
| --- | --- |
| [backend](backend) | API, SQLite models, adaptive scoring, and workflow test |
| [dashboard](dashboard) | Teacher dashboard and sample-question loader |
| [flutter_app](flutter_app) | Student registration, quizzes, hints, and progress views |

## Run locally

Use Python 3.13, Node.js with npm, and the Flutter stable SDK with Chrome. Run the following commands from a fresh checkout. Each service uses its own terminal.

### 1. Start the API

Windows PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\python -m pip install -r backend/requirements.txt
cd backend
..\.venv\Scripts\python -m uvicorn main:app --reload --port 8000
```

On macOS or Linux, use the virtual environment’s `bin/python` executable. The API creates its database on first startup. Explore the endpoints in the [interactive API documentation](http://localhost:8000/docs).

### 2. Open the teacher dashboard

```sh
cd dashboard
npm ci
npm start
```

Open the [teacher dashboard](http://localhost:3000) and select **Load sample questions**. Repeating this action preserves existing samples. After installing dependencies, Windows users can launch both the API and dashboard with `START_ALL.bat`.

### 3. Try the student experience

```sh
cd flutter_app
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 3001
```

Register a demo learner in class 6, start a quiz, and submit an answer. Refresh the teacher dashboard to see the attempt and updated accuracy.

## Configuration

| Setting | Used by | Default |
| --- | --- | --- |
| `DATABASE_URL` | API | SQLite database at `backend/vidyaai.db` |
| `REACT_APP_API_URL` | Teacher dashboard | `http://localhost:8000` |
| `--dart-define=API_URL=…` | Student app | `http://localhost:8000` |

This is a local demonstration using fictional student profiles. Teacher and progress endpoints currently have no access controls. Keep the API on localhost and use demo passwords.

## Verification

From the repository root on Windows:

```powershell
.\.venv\Scripts\python -m pip install httpx
cd backend
..\.venv\Scripts\python -m unittest discover -s tests -v
cd ../dashboard
npm run build
cd ../flutter_app
flutter build web
```

The API test uses an isolated in-memory database. It checks registration, successful and failed login, student-list privacy, question seeding, answer submission, and the teacher’s summary.
