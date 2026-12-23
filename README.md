# OverdriveX

Overdrive for BYD cars: an app for the car's own Android screen, and one phone
app for iPhone and Android. The first car is the Sealion 7.

This is an independent project and is not affiliated with BYD.

| Folder | What it holds |
| --- | --- |
| [`contract/`](contract) | The messages the car and phones exchange, with examples every app is tested against |
| [`car/`](car) | The car app, in Kotlin |
| [`phone/`](phone) | The iPhone and Android app, in Flutter |
| [`packages/car_link/`](packages/car_link) | The phone side of the contract |
| [`packages/simulated_car/`](packages/simulated_car) | A pretend car, for development and demo mode |

## Where it stands

- The phone app pairs with the simulated car and shows its status and location.
- The car app opens but does not record, read the car or accept phones yet.
- Nothing has been tested in a real car.
