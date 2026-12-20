
package models

import "time"

type UserRole struct {
    ID        uint      `gorm:"primaryKey;autoIncrement" json:"id"`
    UserID    uint      `gorm:"not null;uniqueIndex:idx_user_role" json:"user_id"`
    RoleID    uint      `gorm:"not null;uniqueIndex:idx_user_role" json:"role_id"`
    CreatedAt time.Time `gorm:"not null;default:CURRENT_TIMESTAMP" json:"created_at"`

    Role Role `gorm:"foreignKey:RoleID;references:ID" json:"role,omitempty"`
}

func (UserRole) TableName() string {
    return "user_roles"
}
