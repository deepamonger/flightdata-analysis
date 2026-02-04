select * from Airports;
select * from Flights;

  select * from Tickets; 
    select * from airlines;


 select * from Passengers;
 

 --Q1. find the busiest airport by the number of flights take off

 select a.name, count(*)  as international from   flights f join airports a on f.origin = a.airportID  group by a.name order by international desc;

 --q2 total number of tickets sold per airlines

select a.name as airline, count(*) as ticket_sold from Flights f 
join Tickets T on t.flightID = f.flightID
join  airlines a on f.airlineID = a.airlineID
group by a.name order by ticket_sold desc;

--@3 list all flight operated by indigo, with airports name (orgin and destination)


select f.FlightID, ab.name as orgini, ab2.name as destination from  flights f join Airlines a on a.airlineID = f.airlineID
join Airports ab on  f.Origin = ab.airportID
join airports ab2 on f.destination = ab2.AirportID where a.name = 'indigo'

--Q4 for each airport, show the top airline by number of flights departing from there

with cte_flightrank as(
select *, 
rank() over (partition by  origin order by flightcount desc) as rn 
from(
select f.origin, f.AirlineID, count(*) as flightcount from  
Flights f group by f.Origin, f.AirlineID) t
)
 select A.name as airportname, al.name as airline_namer, flightcount from cte_flightrank r join airports A on r.Origin =a.AirportID 
join airlines al on r.AirlineID = al.AirlineID
 where rn = 1;

--for each flight,show time in hours and categorizes it as short (2h), medium (2-5h), long(>5h)

select flightID, 
        DepartureTime,
        arrivalTime,
         DATEDIFF(MINUTE, DepartureTime, ArrivalTime ) / 60 as Durationhours,
   case 
        when DATEDIFF(MINUTE, DepartureTime, ArrivalTime )< 120 then 'short'
        when DATEDIFF(MINUTE, DepartureTime, ArrivalTime )< 300  then 'medium'
    else 'long'
end as flightcategory

      from Flights

--show each passenger's first and  last flights dates and number of flights

with cte_flightno as (

select t.PassengerID, 
min(f.departureTime) as firstflight,
min(f.departureTime) as lastflight,
count(*) as totalflight

from Tickets t join Flights f on f.flightID = t.flightID
 group by PassengerID)

 select P.name, cte.firstflight, cte.lastflight, cte.totalflight 
 from cte_flightno cte
 join Passengers p on cte.passengerID = P.PassengerID;


--Q7. find flights with the higest price tickets tolds for each route(orgin-> destination)

with cte_ticket as(select f.origin, f.destination, t.ticketID, t.price,
rank() over (partition by f.origin, f.destination order by t.price) as rk
from Flights f join tickets t on t.FlightID = f.FlightID)

select a1.name as origin,a2.name as destination,
ct.price from cte_ticket ct join airports a1 on ct.origin = a1.airportID
join  airports a2 on ct.destination = a2 .airportID where rk =1;

--Q8. find the highest spending passenger in each frequent flyeer status group
 
 with cte_spending as (select *, 
 
 rank() over (partition by FrequentFlyerStatus order by total_spend desc) as rn
 from(
         select p.Name, p.PassengerID,  p.FrequentFlyerStatus, sum(t.price) as total_spend 
         from Passengers p join Tickets t on p.PassengerID = 
         t.PassengerID group by p.PassengerID,p.Name, p.FrequentFlyerStatus
         )  t
 
)
 select name, FrequentFlyerStatus, total_spend from cte_spending where rn = 1;
 
 --Q9. find the total revenue and number of tickets sold for each airlines, and rank the airlines  total?
 
with cte_total as (
 select
 
 a.AirlineID, a.Name as airlines,
 count(t.TicketID) as ticketsold,
 sum(t.price) as total_price
 
 from Tickets t join Flights f on f.FlightID  = t.FlightID 
 join airlines a on f.AirlineID = a.AirlineID group by a.AirlineID, a.name
 ) 

 select  airlines, ticketsold, total_price, 
 rank() over (order by total_price desc) as revenue from cte_total

 --Q10. for each passenger, identify their most frequently used airlines,if 
 --passenger has multiple airlines with the same highest usage, show all the airlines 

 
   with cte_rank  as (
 select *, rank() over  ( partition by passengerID order by airline_travel desc) as rank_w from
 ( select p.PassengerID, p.name as passenger_name, a.AirlineID as airlinename, a.name ,count(*) as airline_travel
from Passengers p
          
        join Tickets t on t.PassengerID = p.PassengerID
         join Flights f on f.FlightID = t.FlightID
         join Airlines a on a.AirlineID = f.AirlineID
         group by p.PassengerID,p.name,a.AirlineID, a.name ) t

         )
 select PassengerID, passenger_name, airlinename from  cte_rank where rank_w =1;