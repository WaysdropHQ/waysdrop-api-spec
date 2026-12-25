# What our API can do

An API lets another company's software use Waysdrop by itself, without a person opening the Waysdrop app.

- **API key:** a private password for that company's software, so we know who is asking. It is created in our developer dashboard. Some keys must stay secret; a second kind is safe to use on a website.
- **Webhook:** a message we send to their software by itself when something happens, such as "the package was delivered".

Everything in the "today" lists is live now. Last checked on 25 December 2026, against server release 136.

## Businesses sending deliveries (today)

### Before booking

- List the countries, states and cities
- List the vehicle types
- Work out the distance and travel time between two places
- Save, change and remove the packages you want to send
- List your saved packages that are not in a delivery yet
- Upload photos, up to 7 at a time
- Get a delivery price before booking
- Check exchange rates and convert amounts between currencies

### Booking

- Book a delivery from one pickup to one drop-off
- Book one delivery with up to 10 pickups and 20 drop-offs (21 stops in all)
- Let Waysdrop put the stops in the best order, or keep your own order
- Choose a vehicle type
- Choose standard, priority, or a set day and time
- Choose any nearby courier, your saved couriers, one courier company or one courier (for stop-by-stop bookings)
- Choose who pays for delivery: you, the receiver, or half each (the last two need a single drop-off)
- Pay from your business wallet, once the account owner has allowed it for that key
- Get a payment page to pay on instead
- Have the courier collect the price of the goods from the receiver (pay on delivery)
- Ask for a code at pickup and from each receiver before the package changes hands
- Choose whether receivers are told about their delivery
- Add your own order number and a short note
- Send the same request again safely after a lost connection: with the same safety key, it books and charges once

With saved couriers or one chosen courier, the delivery is offered to others if they have not taken it after 2 hours. A chosen courier company is the only one offered the job.

### After booking

- See the deliveries you booked through the API, and search by tracking number
- Check one delivery: its progress, its stops, its courier and where the courier is
- Cancel a delivery before the package is collected
- Send the pickup person a new link to confirm the courier's code
- Send the same packages again if the delivery was cancelled before pickup

### Money and account

- Check your business wallet balance
- Take a payment from your customer into your wallet through a payment page
- Look up a payment using your own reference number
- Know the exact amount your wallet gets, even when the customer pays in another currency (if they pay within an hour)
- See your account's country, currency and store name

## Courier companies (today)

A courier company can run its Waysdrop jobs from its own system, while the app keeps working as it does today.

### Jobs

- See new job requests and your own jobs
- Accept or decline a job for a rider
- Give a job to one of your riders, or move it to another, before the package is collected

### Stops

- Say when a rider is on the way, has arrived, has finished a stop or could not finish it
- Get the pickup code to show at the pickup
- Send proof: a photo or signature, the receiver's code and the receiver's name

### Riders and vehicles

- Invite, change and remove riders (a new rider has to accept the invite)
- Add, change and remove vehicles, with a photo
- Send your riders' locations

### Messages from us

- Hear instantly about new, closed, assigned, changed, cancelled and completed jobs, and about riders and vehicles
- Send yourself a test message from the courier website

### Practice

- Try everything with a practice key: pretend jobs, riders and vehicles that never reach real people or move money
- Make things happen on purpose, such as a customer who does not pay or another courier who takes the job
- Practice needs no approval from us

### The rules

- Only the owner of a courier company can create a key
- The company must be verified, and Waysdrop approves it once before its first real key
- The owner chooses what each key is allowed to do, and can limit it to the company's own internet addresses
- A company reaches only its own jobs, riders and vehicles
- Customer names, phone numbers and full addresses show only after a job is accepted, and are hidden again when it ends
- A courier key can never withdraw money or change bank details
- It is for package deliveries. Store orders, errands, offering your own price and handing a job over after collection stay in the app

## Online stores and their shoppers (today)

For a business that has a Waysdrop store and wants to sell from it on its own website. A key only reaches its own stores.

### Your store

- See your stores, their opening hours and return policy, and when a store on holiday is back
- List your branches, and which ones let buyers collect
- List your published products and their prices
- See how many of each item a branch can sell, and sell from that branch
- See the offers your store pays for that apply automatically
- Add or update up to 100 products at a time, matched by your own product code
- Take a product off sale, or put it back
- Set how many of each item a branch has, up to 500 at a time
- List all the orders placed with your keys, and catch up on changes after your system was down

### Your shoppers

- Sign a shopper in with a code sent to their phone or email, and sign them out
- Price a shopper's bag before they order
- Let the shopper choose delivery, or collection from a branch
- Place an order and send the shopper to a payment page (needs a phone sign-in)
- Follow an order: its status, its payment and its tracking link
- List a shopper's orders at your store
- Let a shopper offer a price where your store allows it, then accept, decline, counter or take it back
- Check what a shopper can return, and price the return
- Book a return when your store pays the whole return delivery fee

## Websites using our widget (today)

The widget is a ready-made Waysdrop window that a courier company or a store adds to its own website with one line of code.

### Both

- Open it from our floating button or from your own button
- Let it work only on the websites you list
- Show your business name inside the window
- Choose the button's colour and words
- Tell your website when a payment succeeds or fails

### Courier companies

- Let visitors get a price and book a delivery with you
- Let visitors book several pickups and drop-offs at once
- Let visitors pay online and track their delivery

### Stores

- Let visitors browse your products and fill a cart
- Let visitors check out with a phone code, add an address and pay online

A website can also use the safe-to-show key to list places and vehicle types, show delivery prices, convert currencies and take payments.

## Sign in with Waysdrop (today)

A button on another company's website or app.

- Let people sign in with the Waysdrop account they already have
- Ask the person's permission before sharing their details
- Read their name, phone number and photo
- Read their email address
- Read the names of their stores or courier businesses
- Keep them signed in, or end that access
- Let people see which apps they allowed, and remove them

## Ready-made code libraries (today)

Free code that saves a developer from writing the calls by hand, version 2.5.0.

- Use Node.js, Python, Go, PHP, Rust or Flutter
- Use one library for deliveries, online stores, courier companies and "Sign in with Waysdrop"
- Check that a webhook message really came from Waysdrop
- Send a failed call again without booking or charging twice

They can't set up webhook addresses or upload package photos yet: use the dashboard or a plain call for those.

## Instant updates, or webhooks (today)

### What you can hear about

- Hear when a delivery is created, accepted by a courier, collected or on the way
- Hear when a delivery is delivered, partly delivered, failed or cancelled
- Hear when a courier arrives at a stop, completes it or cannot complete it
- Hear when stops are added, removed or put in a new order
- Hear when an order is placed, accepted, declined, ready, completed or cancelled
- Hear when a checkout is paid or cancelled
- Hear when a payment succeeds or is refunded
- Hear when your products, stock, offers or store details change
- Hear when a price offer is made or changes

### What you can manage

- Choose where messages are sent and which ones you get
- Check that a message really came from Waysdrop
- Send a test message
- See what was sent and whether it arrived
- Get a message again if your system did not answer
- Resend one message, or replay earlier ones
- Change the secret used to prove messages are ours
- Pause or remove a place where messages are sent

## What it can't do

- Practise inside the live system, except for courier companies (everyone else tests on a separate test system with its own keys)
- Withdraw money, send money to a bank or change bank details
- Take one payment above our limit when the customer pays in another currency than your wallet's (staff set the limit; it is $3,000 today)
- Spend a shopper's Waysdrop wallet
- Agree a different delivery price with a courier
- Share one delivery between several couriers
- Cancel a delivery after the package is collected
- See or cancel deliveries that were booked in the app
- Bring your customer back to your own website after they pay for a delivery through a payment page from the API (store orders can)
- Accept, decline or prepare your store's orders, or answer shoppers' price offers (the store does this in Waysdrop)
- Create a store or branch, or delete a product
- List your discount codes
- Book a return where the shopper pays part of the fee (the shopper does this in the app)
- Offer collection, or a box for discount codes, in the store widget
- Book or pay for anything on a person's behalf through "Sign in with Waysdrop"
- Send a message when a payment fails (not sent yet)

---

**Keep this true:** update this file with every API release.
