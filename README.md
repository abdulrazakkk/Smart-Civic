# Smart Civic – AI Powered Citizen Engagement Platform

## Overview

Smart Civic is an AI-powered citizen engagement platform that enables people to report civic issues such as potholes, garbage, water leakage, broken streetlights, drainage problems, and other public infrastructure concerns.

The platform bridges the gap between citizens and municipal authorities by providing a transparent, intelligent, and efficient complaint management system.

Unlike traditional complaint portals, Smart Civic uses **Google Gemma** as the intelligence layer to automatically analyze every complaint before it enters the complaint management workflow.

---

## Problem Statement

Most existing civic complaint systems require manual review of every complaint before it is assigned to the appropriate department. This process is slow, inconsistent, and often delays issue resolution.

Smart Civic addresses this challenge by automating complaint analysis using AI, enabling faster and more accurate decision-making.

---

## Key Features

- User Authentication
- AI-assisted Complaint Reporting
- Image Upload Support
- Interactive Location Mapping
- Live Complaint Tracking
- Admin Dashboard
- Analytics Dashboard
- Notifications
- Leaderboard & Rewards
- Emergency SOS
- Responsive UI

---

## Gemma Integration

Google **Gemma** is the core intelligence engine of Smart Civic.

Every complaint submitted by a citizen is first analyzed by Gemma before being stored in the system.

Gemma performs the following tasks:

- Understands the complaint using natural language
- Identifies the issue category
- Predicts the priority level
- Assigns the appropriate municipal department
- Generates a short summary for administrators
- Suggests recommended actions
- Estimates resolution time
- Assists in detecting duplicate complaints

By automating these tasks, Gemma reduces manual effort and enables faster complaint processing.

---

## Workflow

Citizen Reports Issue

↓

Gemma AI Analysis

↓

Issue Classification

↓

Priority Prediction

↓

Department Assignment

↓

Complaint Stored in Database

↓

Admin Dashboard

↓

Status Updates to Citizen

---

## Technology Stack

### Frontend
- React
- Vite
- Tailwind CSS
- TypeScript

### Backend
- Node.js
- Express.js

### Database
- Supabase

### Artificial Intelligence
- Google Gemma

### Maps
- Leaflet
- OpenStreetMap

### Charts
- Chart.js

---

## Project Structure

```
project/
│
├── src/
├── supabase/
├── public/
├── package.json
├── vite.config.ts
├── tailwind.config.js
├── tsconfig.json
└── README.md
```

---

## Installation

Clone the repository

```bash
git clone <repository-url>
```

Move into the project directory

```bash
cd project
```

Install dependencies

```bash
npm install
```

Start the development server

```bash
npm run dev
```

---

## Future Enhancements

- Voice-based complaint submission
- Multilingual support
- Predictive civic analytics
- IoT sensor integration
- Real-time municipality integration

---

## Impact

Smart Civic improves communication between citizens and government authorities by making complaint management faster, smarter, and more transparent.

The integration of Google Gemma enables intelligent complaint analysis, helping authorities prioritize issues efficiently while reducing manual effort.

---

## Team

Team Name: FALCON

Team Members:
- SS Abdul Razak
- Yeddula Charan
- Shaik Abdul Rehman
- Vinay V

---

## License

This project was developed as part of a Hackathon and is intended for educational and demonstration purposes.
