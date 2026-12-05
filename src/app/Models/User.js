class User extends Model {
    table = "users";
    primaryKey = "id";
    timestamps = true;
    softDeletes = true;

    guarded = ["id"];

    hidden = [
        "session",
        "session_expires_at",
        "password",
        "deleted_at",
    ];

    casts = {};
}
