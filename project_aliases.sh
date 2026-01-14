#!/bin/bash
# Project Status Tracking - Bash Aliases
# Source this file in your .bashrc: source ~/public/project_aliases.sh

# Quick project status overview
alias project-status='cat /home/k1/public/PROJECT_STATUS.log'
alias ps-log='cat /home/k1/public/PROJECT_STATUS.log'

# Convert status to markdown
alias ps-md='loglog /home/k1/public/PROJECT_STATUS.log'
alias project-status-md='loglog /home/k1/public/PROJECT_STATUS.log > /home/k1/public/PROJECT_STATUS.md && cat /home/k1/public/PROJECT_STATUS.md'

# Update all project statuses
alias update-status='/home/k1/public/update_project_status.sh'
alias sync-status='/home/k1/public/update_project_status.sh'

# Navigate to projects
alias cdpublic='cd /home/k1/public'
alias cdprojects='cd /home/k1/public'

# Show individual project status
psproject() {
    if [ -z "$1" ]; then
        echo "Usage: psproject <project-name>"
        echo "Available projects with STATUS.log:"
        find /home/k1/public -maxdepth 2 -name "STATUS.log" -exec dirname {} \; | xargs -n1 basename
    else
        if [ -f "/home/k1/public/$1/STATUS.log" ]; then
            cat "/home/k1/public/$1/STATUS.log"
        else
            echo "No STATUS.log found for project: $1"
        fi
    fi
}

# Edit individual project status
edit-status() {
    if [ -z "$1" ]; then
        echo "Usage: edit-status <project-name>"
        echo "Available projects with STATUS.log:"
        find /home/k1/public -maxdepth 2 -name "STATUS.log" -exec dirname {} \; | xargs -n1 basename
    else
        if [ -f "/home/k1/public/$1/STATUS.log" ]; then
            ${EDITOR:-nano} "/home/k1/public/$1/STATUS.log"
            echo "Don't forget to run: update-status"
        else
            echo "No STATUS.log found for project: $1"
        fi
    fi
}

# Create STATUS.log for a new project
new-project-status() {
    if [ -z "$1" ]; then
        echo "Usage: new-project-status <project-name>"
        echo "This will copy the template STATUS.log to the specified project"
    else
        if [ -d "/home/k1/public/$1" ]; then
            if [ -f "/home/k1/public/$1/STATUS.log" ]; then
                echo "STATUS.log already exists for $1"
            else
                cp /home/k1/public/claude_code_project_template/STATUS.log "/home/k1/public/$1/STATUS.log"
                echo "✓ Created STATUS.log for $1"
                echo "  Edit it now: edit-status $1"
            fi
        else
            echo "Project directory does not exist: /home/k1/public/$1"
        fi
    fi
}

# List all projects and their stages
list-projects() {
    echo "Projects with STATUS.log:"
    echo "========================"
    for status_file in /home/k1/public/*/STATUS.log; do
        if [ -f "$status_file" ]; then
            project_name=$(basename "$(dirname "$status_file")")
            stage=$(grep "Stage:" "$status_file" | head -1 | sed 's/.*Stage:[[:space:]]*//')
            mode=$(grep "Development Mode:" "$status_file" | head -1 | sed 's/.*Development Mode:[[:space:]]*//')
            updated=$(grep "Last Updated:" "$status_file" | head -1 | sed 's/.*Last Updated:[[:space:]]*//')

            echo ""
            echo "$project_name"
            echo "  Stage: $stage"
            echo "  Mode: $mode"
            echo "  Updated: $updated"
        fi
    done
    echo ""
}

# Show help for project status commands
ps-help() {
    cat << 'EOF'
Project Status Tracking - Available Commands
============================================

Viewing Status:
  project-status       - View master project status log
  ps-log              - Same as project-status (shorthand)
  ps-md               - Convert master status to markdown
  psproject <name>    - View specific project's STATUS.log
  list-projects       - List all projects with their stages

Updating:
  update-status       - Regenerate master status from all projects
  sync-status         - Same as update-status (alias)
  edit-status <name>  - Edit a project's STATUS.log

Creating:
  new-project-status <name>  - Create STATUS.log for a project

Navigation:
  cdpublic           - Go to /home/k1/public
  cdprojects         - Same as cdpublic

Help:
  ps-help            - Show this help message

Examples:
  project-status                    # View all projects
  psproject stock_research          # View stock_research status
  edit-status cantstop-game         # Edit cantstop-game status
  update-status                     # Regenerate master status
  new-project-status my-new-project # Create status for new project

EOF
}

echo "✓ Project status aliases loaded. Type 'ps-help' for available commands."
