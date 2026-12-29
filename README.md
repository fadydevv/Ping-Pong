# Introduction:
This is a ping-pong game with 5 unique game modes: Classic, Frost, Fire, Cursed and with a Friend. As for the opponent, the game features 4 different AIs *(They are algorithms but we'll call them ais)* that control the AI paddle.

![game modes](https://cdn.hackclub.com/01a2c3d8-38fc-7a7e-a2b7-d8fdec36612d/gamemodes%20(2).png)


# Game Modes:
### **1. Classic:**
It is a simple ping pong game which matches the style of the original pong game!

![classic game mode](https://cdn.hackclub.com/01a2c371-8664-74e6-a6e7-15cc903f495c/paste-1798575325298.png)

### **2. Frosty:**
A modified version of classic where I drew some simple art for the paddles and ball. Then I decreased `deceleration` and increased `acceleration` to mimic the slipperiness of ice

![frosty game mode](https://cdn.hackclub.com/01a2c372-6a8d-793a-a3ba-0c10f4055a00/paste-1798575383830.png)

### **3. Fire:**
In this game mode, the user and ai have to **evade** the ball and the fire on the sides of the screen. Both paddles have a health bar and whoever "dies" loses. 

![fire game mode](https://cdn.hackclub.com/01a2c374-d717-7d29-b26d-8fba5ee44c94/paste-1798575542653.png)

> To make this game mode challenging, up to 5 balls spawn for the paddles to avoid. The balls have a 0.8 seconds before launching, giving the player a warning

### **4. With a Friend:**
Self explanatory.

**W & S** for the *left* paddle

**Up and down** arrow for the *right* paddle

### **5. Cursed:**
This game mode was made as an easter egg for [Hack Club Crossroads](https://crossroads.hackclub.com/)
> The easter egg is at the crossroads in the game mode selection page. If you want to find out more about this game mode try it out yourself :)


# AIs:
This section is split into 2 parts: 
1. <u>Classical AI:</u> Responsible for the classic game modes
2. <u>Fire AI:</u> Responsible for the fire game mode as it requires a different method for tracking
## Classical AI:
### **Easy:**
The ball's position equal to the paddle's position. The ai is as simple as it gets

The rate of losing increases as the ball's speed increases since the paddle cannot move as fast as the ball. This can also occur when the ball collides multiple times, like here:

![multiple collisions](https://cdn.hackclub.com/01a2c37f-d244-7570-910a-d1b118b47a74/paste-1798576262404.png)
### **Medium -> Impossible:**
In here, the ai is predicting the position of the ball 3 seconds ahead of time. This is done though this equation:

$$\mathbf{p}_{new} = \mathbf{p}_{old} + \mathbf{d} \cdot v \cdot \Delta t$$

where: 
- $\mathbf{p}$ is the `global_position` of the ball
- $\mathbf{d}$ is `movedir` of the ball
- $\mathbf{v}$ is `speed` of the ball
- $\mathbf{\Delta t}$ is the time between each frame

Then the point is appended into an array and a line is drawn.
After that the error is added to the ai's target position according to a random range within `ai_error`, making each difficulty different and making the movement more human

## Fire AI:
In here, the ai is different due to 2 factors:
1. There is more than one ball
2. The paddle has to avoid the ball not go to it (+ the movement shouldn't be too robotic)

Both AIs use `danger` array to avoid the fireballs
`get_danger_heights()` returns the array by following these steps:
1. gets the horizontal distance between the paddle and ball
2. calculates the time before collision through this equation (time = distance/speed):

$$\mathbf{t} = \frac{\mathbf{s_x}}{\mathbf{d} \cdot v} + t_{delay}$$

where:
- $\mathbf{s_x}$ is horizontal displacement between paddle & ball
- $\mathbf{d}$ is `movedir` of the ball
- $\mathbf{v}$ is `speed` of the ball
- $\mathbf{t_{delay}}$ is the time before launching (0.8 s)

3. Appends the information about the ball `[time_until_collision, danger_y]`
4. Loops through all the balls in the scene
5. Orders the balls according to the closest one (shortest time)
6. Removes the time column and returns `danger_y`

Then they both pick a position to move so as to dodge as much balls as possible. They get this position by randomly attempting 30 possible positions, checking if the position is safe through `is_safe()`, and going to that position. If no position was found after those 30 attempts, it picks a spot far from the closest ball
### **Easy:**
It appends in `danger_y` as the `global_position.y` of the ball *(just like the classical ai's easy)*
### **Medium -> Impossible:**
It appends  `ai_guess` where ai_guess is derived from the same calculation as the classical, but this time, this guess is stored inside the ball so that every ball has its own guess from the ai

Here is the attempt for the ais to guess the position of the ball

![fire mode guess](https://cdn.hackclub.com/01a2c3c2-3fc8-7d09-8198-801155d64dd2/paste-1798580615456.png)


# Timelapses:
- [Drawing ice textures](https://lapse.hackclub.com/timelapse/hAsXaTUrhfGf)
- [Drawing fire textures](https://lapse.hackclub.com/timelapse/e6rR8QaT2_LU)
