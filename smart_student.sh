
#!/bin/bash

STUDENT_FILE="students.txt"
ATTENDANCE_FILE="attendance.txt"

touch "$STUDENT_FILE"
touch "$ATTENDANCE_FILE"

while true
do
    echo "========================================"
    echo "    SMART STUDENT MANAGEMENT SYSTEM"
    echo "========================================"
    echo "1. Add New Student"
    echo "2. View All Students"
    echo "3. Search Student"
    echo "4. Mark Attendance"
    echo "5. View Attendance Report"
    echo "6. Exit"
    echo "========================================"

    read -p "Enter your choice: " choice

    case $choice in

    1)
        echo "========================================"
        echo "             ADD NEW STUDENT"
        echo "========================================"

        read -p "Enter Student ID: " sid
        read -p "Enter Student Name: " name
        read -p "Enter Department: " department
        read -p "Enter Semester: " semester
        read -p "Enter Phone Number: " phone

        if [[ -z "$sid" || -z "$name" || -z "$department" || -z "$semester" ]]
        then
            echo "Required fields cannot be empty!"

        elif [[ "$sid$name$department$semester$phone" == *"|"* ]]
        then
            echo "Invalid character! Do not use |"

        elif awk -F ' *[|] *' -v id="$sid" '$1==id {found=1} END {exit !found}' "$STUDENT_FILE"
        then
            echo "Student ID Already Exists!"

        else
            echo "$sid | $name | $department | $semester | $phone" >> "$STUDENT_FILE"
            echo "Student Record Added Successfully!"
        fi
        ;;

    2)
        echo "========================================"
        echo "              STUDENT RECORDS"
        echo "========================================"

        if [ -s "$STUDENT_FILE" ]
        then
            printf "%-8s %-20s %-22s %-12s %-15s\n" \
            "ID" "Name" "Department" "Semester" "Phone"

            echo "-----------------------------------------------------------------------"

            awk -F ' *[|] *' '{printf "%-8s %-20s %-22s %-12s %-15s\n", $1, $2, $3, $4, $5}' "$STUDENT_FILE"

            echo "-----------------------------------------------------------------------"
        else
            echo "No Student Records Found!"
        fi
        ;;

    3)
        echo "========================================"
        echo "              SEARCH STUDENT"
        echo "========================================"

        read -p "Enter Student ID or Name: " search

        if [ -s "$STUDENT_FILE" ]
        then
            awk -F ' *[|] *' -v q="$search" '
            tolower($1)==tolower(q) || index(tolower($2),tolower(q))>0 {
                printf "\nStudent ID: %s\n", $1
                printf "Student Name: %s\n", $2
                printf "Department: %s\n", $3
                printf "Semester: %s\n", $4
                printf "Phone: %s\n\n", $5
                found=1
            }
            END {
                if (!found)
                    print "No Student Found!"
            }' "$STUDENT_FILE"
        else
            echo "No Student Records Found!"
        fi
        ;;

    4)
        echo "========================================"
        echo "              MARK ATTENDANCE"
        echo "========================================"

        read -p "Enter Student ID: " sid

        if ! awk -F ' *[|] *' -v id="$sid" '$1==id {found=1} END {exit !found}' "$STUDENT_FILE"
        then
            echo "Student ID Not Found!"
        else
            echo "1. Present"
            echo "2. Absent"

            read -p "Select Attendance Status: " status

            case $status in
                1)
                    attendance="Present"
                    ;;
                2)
                    attendance="Absent"
                    ;;
                *)
                    echo "Invalid Attendance Choice!"
                    continue
                    ;;
            esac

            today=$(date +%Y-%m-%d)

            if awk -F ' *[|] *' -v d="$today" -v id="$sid" '$1==d && $2==id {found=1} END {exit !found}' "$ATTENDANCE_FILE"
            then
                echo "Attendance Already Marked Today!"
            else
                echo "$today | $sid | $attendance" >> "$ATTENDANCE_FILE"
                echo "Attendance Marked Successfully!"
            fi
        fi
        ;;

    5)
        echo "========================================"
        echo "             ATTENDANCE REPORT"
        echo "========================================"

        if [ -s "$ATTENDANCE_FILE" ]
        then
            printf "%-15s %-15s %-22s %-12s\n" \
            "Date" "Student ID" "Student Name" "Status"

            echo "----------------------------------------------------------------"

            while IFS='|' read -r record_date sid status
            do
                record_date=$(echo "$record_date" | xargs)
                sid=$(echo "$sid" | xargs)
                status=$(echo "$status" | xargs)

                name=$(awk -F ' *[|] *' -v id="$sid" '$1==id {print $2; exit}' "$STUDENT_FILE")

                printf "%-15s %-15s %-22s %-12s\n" \
                "$record_date" "$sid" "$name" "$status"

            done < "$ATTENDANCE_FILE"

            echo "----------------------------------------------------------------"
        else
            echo "No Attendance Records Found!"
        fi
        ;;

    6)
        echo "Thank You for Using Smart Student Management System!"
        break
        ;;

    *)
        echo "Invalid Choice! Try Again."
        ;;
    esac

    echo ""
done