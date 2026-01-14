#!/bin/bash
# Updates the master PROJECT_STATUS.log from individual project STATUS.log files
# Usage: ./update_project_status.sh

MASTER_FILE="/home/k1/public/PROJECT_STATUS.log"
TEMP_FILE="/tmp/project_status_temp.log"
PUBLIC_DIR="/home/k1/public"

echo "Scanning for STATUS.log files in $PUBLIC_DIR..."

# Initialize counters
total_projects=0
active_projects=0
production_projects=0
template_projects=0

# Arrays to hold projects by category
declare -a active_list
declare -a production_list
declare -a unknown_list

# Scan for STATUS.log files
for status_file in "$PUBLIC_DIR"/*/STATUS.log; do
    if [ -f "$status_file" ]; then
        project_name=$(basename "$(dirname "$status_file")")

        # Skip the template itself in the aggregation
        if [ "$project_name" = "claude_code_project_template" ]; then
            ((template_projects++))
            continue
        fi

        ((total_projects++))

        # Extract key information from loglog format (same line after colon)
        last_updated=$(grep "Last Updated:" "$status_file" | head -1 | sed 's/.*Last Updated:[[:space:]]*//')
        mode=$(grep "Development Mode:" "$status_file" | head -1 | sed 's/.*Development Mode:[[:space:]]*//')
        stage=$(grep "Stage:" "$status_file" | head -1 | sed 's/.*Stage:[[:space:]]*//')
        next_milestone=$(grep "Next Milestone:" "$status_file" | head -1 | sed 's/.*Next Milestone:[[:space:]]*//')

        # Determine category based on stage
        if [[ "$stage" =~ "Production Ready" ]] || [[ "$stage" =~ "Maintenance Mode" ]]; then
            production_list+=("$project_name|$stage|$mode|$last_updated|$next_milestone")
            ((production_projects++))
        elif [[ "$stage" =~ "Initial Setup" ]] || [[ "$stage" =~ "POC" ]] || [[ "$stage" =~ "MVP" ]] || [[ "$stage" =~ "Beta" ]]; then
            active_list+=("$project_name|$stage|$mode|$last_updated|$next_milestone")
            ((active_projects++))
        else
            unknown_list+=("$project_name|$stage|$mode|$last_updated|$next_milestone")
        fi

        echo "  Found: $project_name (Stage: $stage)"
    fi
done

echo "Generating master status file..."

# Create header
cat > "$TEMP_FILE" << EOF
- Public Projects Overview
    - Last Updated: $(date '+%Y-%m-%d %H:%M')
    - Total Projects with STATUS.log: $total_projects
    - Active Development: $active_projects
    - Production/Maintenance: $production_projects
    - Template Projects: $template_projects

EOF

# Add active development projects
if [ ${#active_list[@]} -gt 0 ]; then
    echo "- Active Development" >> "$TEMP_FILE"
    for project_data in "${active_list[@]}"; do
        IFS='|' read -r name stage mode updated next <<< "$project_data"
        # Add emoji based on stage
        emoji="🟡"
        [[ "$stage" =~ "Beta" ]] && emoji="🔵"
        [[ "$stage" =~ "POC" ]] && emoji="🔴"

        # Add emoji based on mode
        mode_emoji="👤"
        [[ "$mode" =~ "Claude Code" ]] && mode_emoji="🤖"
        [[ "$mode" =~ "Hybrid" ]] && mode_emoji="🔀"

        cat >> "$TEMP_FILE" << EOF
    - $name
        - Stage: $emoji $stage
        - Mode: $mode_emoji $mode
        - Last Updated: $updated
        - Next: $next

EOF
    done
fi

# Add production/maintenance projects
if [ ${#production_list[@]} -gt 0 ]; then
    echo "- Production / Maintenance" >> "$TEMP_FILE"
    for project_data in "${production_list[@]}"; do
        IFS='|' read -r name stage mode updated next <<< "$project_data"

        emoji="🟢"
        [[ "$stage" =~ "Maintenance" ]] && emoji="⚫"

        mode_emoji="👤"
        [[ "$mode" =~ "Claude Code" ]] && mode_emoji="🤖"
        [[ "$mode" =~ "Hybrid" ]] && mode_emoji="🔀"

        cat >> "$TEMP_FILE" << EOF
    - $name
        - Stage: $emoji $stage
        - Mode: $mode_emoji $mode
        - Last Updated: $updated
        - Next: $next

EOF
    done
fi

# Add unknown/other projects
if [ ${#unknown_list[@]} -gt 0 ]; then
    echo "- Other Projects" >> "$TEMP_FILE"
    for project_data in "${unknown_list[@]}"; do
        IFS='|' read -r name stage mode updated next <<< "$project_data"

        mode_emoji="👤"
        [[ "$mode" =~ "Claude Code" ]] && mode_emoji="🤖"
        [[ "$mode" =~ "Hybrid" ]] && mode_emoji="🔀"

        cat >> "$TEMP_FILE" << EOF
    - $name
        - Stage: $stage
        - Mode: $mode_emoji $mode
        - Last Updated: $updated
        - Next: $next

EOF
    done
fi

# Add template section
cat >> "$TEMP_FILE" << 'EOF'
- Template & Reference
    - claude_code_project_template
        - Stage: ⚫ Template
        - Mode: 👤 Manual
        - Status: Enhanced with STATUS.log and stage definitions

EOF

# Add footer
cat >> "$TEMP_FILE" << 'EOF'
- Notes
    - This file is auto-generated from individual project STATUS.log files
    - Add STATUS.log to projects as you work on them
    - Projects without STATUS.log will not appear here
    - Convert to markdown: loglog PROJECT_STATUS.log > PROJECT_STATUS.md
    - Stage emojis: 🔴 POC | 🟡 MVP | 🔵 Beta | 🟢 Production | ⚫ Maintenance
    - Mode emojis: 🤖 Claude Code | 👤 Manual | 🔀 Hybrid
EOF

# Replace master file
mv "$TEMP_FILE" "$MASTER_FILE"

echo "✓ Updated $MASTER_FILE"
echo "  - $total_projects projects with STATUS.log"
echo "  - $active_projects in active development"
echo "  - $production_projects in production/maintenance"
echo ""
echo "To view: cat $MASTER_FILE"
echo "To convert to markdown: loglog $MASTER_FILE > PROJECT_STATUS.md"
