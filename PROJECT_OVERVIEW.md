# Project Management System (PMS) — Project Overview

## 1. Purpose

This repository contains a web application for managing software projects and the people assigned to them. An administrator creates members and skills, forms project teams, and monitors project submissions. Project managers organize project work and assign tasks. Developers view their assigned work, update task progress, and maintain their profiles.

## 2. Technology

| Area | Technologies in the repository |
| --- | --- |
| Web client | React 19, Vite, React Router, Axios, Bootstrap, React Icons |
| API | Node.js, Express 4, Mongoose |
| Database | MongoDB |
| Container deployment | Docker, Docker Compose |
| Automation / infrastructure | Jenkins, Ansible, Terraform for AWS EC2 |

## 3. Repository structure

- `Client/` — React single-page application, role pages, shared contexts, styles, and client Dockerfile.
- `Server/` — Express API, MongoDB schemas, route handlers, and server Dockerfile.
- `ops/ansible/` — EC2 host setup and application deployment playbooks plus inventory/configuration.
- `ops/terraform/` — AWS provider configuration, EC2 and security group resources, variables, and outputs.
- `docker-compose.yaml` — MongoDB, API, and client services connected on a Docker network.
- `Jenkinsfile` — pipeline that checks out the repository, prepares server environment values, builds images, and starts Compose.

## 4. Application roles and workflows

### Administrator

The administrator dashboard includes member creation and listing, skill management, project assignment, project/member views, submitted project review, and profile settings. Adding a project stores project data and updates the assigned manager's and developers' `Work` status/current project fields. The admin context also calculates project progress from developer task statuses.

### Project manager

The project manager dashboard shows project-related views, supports task assignment, provides submitted-task handling, and exposes profile editing. The API can update a project's developer list, save developer task/request arrays, update progress, and mark a project as submitted for review.

### Developer

The developer dashboard provides project and task views, a profile page, and routes for current/all projects. Developer and project task data is represented in nested project objects; task completion feeds the progress calculation used by the administrator context.

### Login and navigation

The login screen offers separate admin, project manager, and developer login paths. Successful login stores a member/admin ID in React state and `localStorage`, then navigates to that role's dashboard. `PageRedirect` renders the three role route trees, and each role page defines its dashboard routes.

## 5. API overview

The Express application mounts these route groups:

| Prefix | Main operations |
| --- | --- |
| `/api/login` | Admin, project manager, and developer login (`POST /admin`, `/PM`, `/dev`) |
| `/api/admin` | Seed default admin; list/create members; mark a member dropped; add/list/remove skills; create/list/complete projects; update admin profile |
| `/api/project_manager` | Update developer roster and requests; update progress; submit a project |
| `/api/developer` | Update a project developer/request list and update developer profile |

Most data-changing operations use `POST`; one developer roster update uses `PUT`. The server also exposes `GET /` as a simple health-style response (`hello`).

## 6. Data model

The Mongoose models are intentionally flexible for project work data:

- **User** (`users`): `email` (unique), `password`. Used for the admin login record.
- **Member** (`members`): first/last name, email, password, age, phone, address, role, skill, and a `Work` object. Project manager and developer accounts use this collection.
- **Project** (`projects`): title, project members, date, and request list. Nested assignment, task, and progress structures are stored as objects/arrays.
- **Skill** (`skills`): a required skill name.

## 7. Local development and configuration

Install dependencies in `Client/` and `Server/` with `npm install`, then run each package's `npm run dev` script in separate terminals. The client Vite development server is configured for port 3000; the API defaults to port 4500.

The API loads `Server/.env` and expects `PORT`, `db` (MongoDB connection string), and `APPLICATION_URL` (comma-separated allowed CORS origins). The client reads `VITE_REACT_API_URL` at build time. Docker Compose expects `Server/.env` to exist and builds the client with `http://localhost:4500/` as its API URL.

## 8. Deployment design

Docker Compose starts MongoDB 6 with a persistent named volume, the API on port 4500, and the client service published on port 3000. Jenkins builds both images and runs Compose. The Ansible configuration playbook installs Docker/Compose and Git on Ubuntu; the deployment playbook clones the repository, validates Compose, builds images, and starts services. Terraform creates an Ubuntu 24.04 EC2 instance in the default VPC and a security group with SSH ingress restricted to the configured `/32` address.

## 9. Important implementation observations

These are observations from the current source, not changes made to it:

- The login routes compare submitted passwords directly with stored password strings. The default admin seeding route uses `admin@mail.com` / `123456` when the `users` collection is empty. Do not expose this setup as-is to an untrusted environment; credentials should be protected and password storage/authentication strengthened.
- The browser-side `AuthenticLogin` check is based on a non-empty React state token. The code writes an ID to `localStorage`, but the shown application startup does not restore the token from storage, and the API routes do not show server-side role authorization middleware. This is a UI navigation gate, not a complete authorization boundary.
- `Server/index.js` calls `process.env.APPLICATION_URL.split(",")`; startup depends on `APPLICATION_URL` being set. The Compose file refers to `Server/.env`, which is ignored by Git and is not included in the repository.
- The client Docker image runs `vite preview` with its package script's port 5173, while Compose maps host port 3000 to container port 3000. `vite.config.js` sets port 3000 for the development server, but does not set the preview port. Confirm the preview/container port before relying on the published client service.
- Terraform's security group currently allows inbound SSH only. The Compose application ports (3000 and 4500) are not opened there, so external browser access would require an additional network rule or a fronting proxy/load balancer.
- The Ansible inventory contains a specific public IP and local private-key path; the deployment playbook also uses a placeholder Git repository URL. These values need to match the intended environment before deployment.
- Project/member schemas keep nested values broadly typed as `Object` or `Array`. This permits flexible task structures, while limiting schema-level validation of their shape.

## 10. Scope of this document

This overview is based on the source files present in this repository. No application behavior was run or tested, and no existing project files were modified to create it.
