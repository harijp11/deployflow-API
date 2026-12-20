
package models

import "time"

type Role struct {
    ID          uint      `gorm:"primaryKey;autoIncrement" json:"id"`
    Name        string    `gorm:"type:varchar(50);not null;uniqueIndex" json:"name"`
    Type        string    `gorm:"type:varchar(50);not null" json:"type"`
    Description *string   `gorm:"type:varchar(255)" json:"description,omitempty"`
    CreatedAt   time.Time `gorm:"not null;default:CURRENT_TIMESTAMP" json:"created_at"`
    UpdatedAt   time.Time `gorm:"not null;default:CURRENT_TIMESTAMP" json:"updated_at"`
}

func (Role) TableName() string {
    return "roles"
}
