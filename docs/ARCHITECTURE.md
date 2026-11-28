# Kiến trúc

```
PlayerBrain ----------------\
AIBrain (đọc WorldSnapshot) --> ActorCommand --> CommandHandler --> Actor
                                                  (priority, queue, cooldown)

WorldQuery (chỉ-đọc) <-- Perception (mỗi actor) --> WorldSnapshot --> AIBehavior
Actor = ActorModel (dữ liệu) + ActorView (hiển thị) + ActorController (nối)
Giao tiếp chéo hệ thống: EventBus (signal)
```
