# SmartTicket — Smart Event Ticketing System

**Oracle PL/SQL Capstone Project · INSY 8311 Database Development with PL/SQL**

| | |
|---|---|
| **Student** | FUMBA Huriro |
| **Student ID** | 25401 |
| **Institution** | Adventist University of Central Africa (AUCA), Faculty of IT |
| **Instructor** | Eric Maniraguha |
| **Academic year** | 2026–2027, Semester I |
| **Repository** | https://github.com/fumbaking/fumba_25401_smartTicket |
| **Current phase** | Phases 0–VI done; next: Phase VII (documentation, innovation, final presentation) |

## Deliverables by phase

Files stay in the folders that each phase's instructions require. This index groups them by phase.

| Phase | Focus | Status |
|---|---|---|
| 0 | Research, data source, proposal | ✅ Done |
| I | Business process modelling (BPMN/UML swimlane) | ✅ Done |
| II | Data sourcing, normalisation, logical design | ✅ Done |
| III | Pluggable database (PDB) creation | ✅ Done |
| IV | Tables, data loading and validation | ✅ Done |
| V | PL/SQL development | ✅ Done |
| VI | Advanced programming and auditing | ✅ Done |
| VII | Documentation, innovation, final presentation | ✅ Done |

### Phase 0: Research, Data Source and Project Proposal

| File | What it is |
|---|---|
| [README.md](README.md) | Project overview: problem, objectives, data source, innovation, planned tables and PL/SQL, references |
| [docs/research/research_log.md](docs/research/research_log.md) | Research log with 8 sources (APA, type, link, key finding, gap) |
| [docs/proposal/FUMBA_25401_SmartTicket_Proposal.pdf](docs/proposal/FUMBA_25401_SmartTicket_Proposal.pdf) · [.docx](docs/proposal/FUMBA_25401_SmartTicket_Proposal.docx) | 2-page proposal |
| [docs/presentation/FUMBA_25401_SmartTicket_Phase0.pptx](docs/presentation/FUMBA_25401_SmartTicket_Phase0.pptx) · [.pdf](docs/presentation/FUMBA_25401_SmartTicket_Phase0.pdf) | 12-slide presentation |

### Phase I – Business Process Modeling

**Selected process: ticket booking, payment and gate admission.** It starts when the organiser publishes an event and its seats, and ends when a ticket holder is admitted or refused at the gate. The database checks the event is open, the seats are free and the buyer stays within 6 tickets, then holds the seats for 15 minutes. It confirms the sale only when the payment matches the booking total, and admits each ticket once. Unpaid holds are released by a scheduler job. Every refused attempt is logged, and the organiser follows sales and fraud attempts on the Power BI dashboard.

| | |
|---|---|
| **Modelling tool** | diagrams.net (draw.io) |
| **Notation** | BPMN 2.0, one pool with 5 swimlanes: Customer, SmartTicket Database, Payment Provider, Gate Staff, Event Organiser |
| **Diagram link (draw.io)** | [Open the diagram in diagrams.net](https://app.diagrams.net/?title=SmartTicket_business_process.drawio#R7V1bU%2BO6sv41roIHKEnO9THXGWoDwyLMOmueUoqtJFo4lrescNm%2F%2FpQk27FjhRhwEjNjeADfZXer1f31zbIHq5c59YiFwJKFwrKHFkI4CC5dihccr8JLnwgLIQsBvCB%2BdMJkhbl4oM6jPAaCJQ4JtBBYEJ9wLBiXF9gjyx5Ed7EQoK6%2BNJSXCnXpxSxY%2BfrePl4RfbzP2CP1FxYCgsmHuisahpT5yS1XL984DpY3zCWehYD7oq%2BDLQD0vdxXvacb71jw%2BOFws2NC%2Fxc9EcanralLwsyJgjFP0CC702G%2BTxyR2Yc5Z8%2FZ0%2BbMyz41wIvoiWCzY%2BJgj%2BRO%2Bz%2FqiqXea9sgdfp3QhfL%2BNHJkRWOz452hEvssufULvXlOGMi%2FoYD4nkpqujrxjuOJiPjCQe8fYGgQrKUvOgJe%2BvoBS3U8oRl92dyhOI1eu%2FWf9dyWP0588VFqKjSQyB42RyxUGsh%2F6a5zu5ZCCQcmDDNwELgDr%2Bu5DgRwL5rIfANC8nevQ0n6WFYaDyLb50MjW%2FvCQPs7x0vRKbx9u9ubi0E0CWQH48zh4ShpFbEuc9ULOWdn%2BnKwz6Rh6wBsvptC4Gr28kvC4GODeW8GuAgFMyXb3En55o8IX32%2BOdNX36P72tOuZw1Z6jZAPA89ab6NeJXQ5k3QoK8yP1LsfIsewgtu489uvAte%2BiRuTzyRLigDvZ60e4VdV15cf95SQWZBNiRd3rmOEhuLy8hLzv5B6bnM2ErIvirhcBLho2jidzQW8%2BpSYFi1l%2BmJkSzFU3GaCIukvtuWNVC44hbzZwbMOblGDfHeLM3hFTmy8bEzX5dZ0k99xq%2FsrUceSiw8xhv9TmRPHUXfyq4tesGy08E5P0Yp%2F9jvsBetCMUmItIrNnZMybyEdFpkm%2BjsyCS29TzBsxjXI3YHgH5ewgytkFBOkIYi%2BTPUFJ%2B9qmzDgVbEZ4j6SA50LKQ%2FYItu38mYnEyW78Sfl6AmHvpABHYMUtyZJDb0bNgnixje9wZj%2BXdo0GMdx0XnD2S1JGO%2BilK0Jj%2Fd9LUzhLVQFPYNtAUlUZSd%2Fbm%2FERgiAWeKSm5Ie0Pjh2l5NwN%2B2oKJ4furi00nvx1rb6D84gXUhAPUicIThcLwvVeEDpL4q49yTjgXzarGJM0xv1x4w0mSY4fl0kS4u9lE7tZFpsE%2BDXHJxvN4I6zJ%2Bpmp%2F%2FNg1ytb9iNFOnyYQg4mLtZbiAvgnAfexUj%2FHjcHYM3CJ8cPy7hm62ihIeNsgi%2FUOreFuUjHXAi8HyepvkT8dfyAPEFf60YTfvj5psSPzl%2BXJq2QWGZD8qiKeOLHElHT3oq%2F%2BAL7NMwO5fv2LMS0f2r1F4Xh8sZw9ytGKHb8vcNQifHj0voLjjq4h6%2BSWUcBJw9EVcZ1pKyIY4tzDQZlziQ%2F65eFhIjuJQAwyVRt8go4AHhdEUEkd%2BReB4NQnK32dVna%2BFRnwwSQ19SGoeB3pjTF%2BIWIL28yMMz4vWx87jgbO27Me18plgteo62AXxXLjZ2P3xdzZgcqEZTPIOK3hk3R10TQ6BRe2ijlMF2LZ9%2Fx0IqpHViD2dMCLYyWHSCBfFwY%2FChU9gKSM%2FRndwFmygrR9p57moZNIISjDoB38IitFEML6VasJ55NJRWuWYapfIFnDrKOtdwQkiwCN%2FCEFz6ZAQMpJV9ERnWvciwzoAIEvSw%2ByvMF9S%2FUATp2WqXZJKL%2BKP04CVq5sGG%2BOnyjgqkiplic6IN%2B%2B2xOnPHtcmrDN56PwuN9UOS3XglmcefhfLP6O%2FR7cNEghCTwffR8Of1aHi%2BG16pxnCnd%2FdXg5EadKDWDUGVAVjZUT9cDf4z0l%2B593fv6rrXvx6l4R7FgzvQHiWJpATTSA93IoHV2SHTUnIzJ3D0j1EhHSvlJC0Q08CSQ3wta3dCS2GAHYmx2MONxRKLJnjZKlU2IZSVTbGoSskm2DYIp04ZwgntF05ICqe%2BhJilssoC4sciaiOX5pyQLy6exs1xr1Ng5tyXIJ6kZM%2FO%2FQ9N9mMMeTPZnyiWlPan%2BAlTD888Mt2mdz3zMzM%2FDQAWnv6tbrHp30YlTH97%2F%2FS35fSfEE%2Fqn8kMB2cr%2FGIh0JKvrRYtJRDOzYz2O3BCyVRv2M2sQmoQ%2Bk2DtdMqQ%2Bg39lO9Ian%2BN%2Faoq8GLjdOBk%2F%2BuSSje58iie71Y3cumyY0VPC6mGhqn%2FuIyDKZyINGetOSh9UqzQxEOBRbrGEDGnjImnqnvsufzL7HsRC9Q5cHO%2FWTSR6w5ddjaF%2FXKuEtGaj%2FKTunYAlsqMSy2JnY7n5eOC7gTB4p03xQGZI%2BLwUASF37Gr2g3EsSXbDVbh3uRoMXzw6u6P3lxvHVIn0gRNOiyaWSJ4cgM7Q1bI7AfQdqF82g4Z5uPEvQng%2FPIRa5ExunYjeyymnffx%2BZVxnlfhi7V3L%2BqNuWqek%2Fm65BoX36E9ADHY6HEF2tgZ4eI7f0cXj1Mr398kyvCcHR7NRpq39h71wQpaufUVx9734A%2FMd73bv%2B4710gAIBdAykfnfvtTlalNsXuGHXqMiwpMuVqWrs5IdBPac7RGdtMe7YxGYCQkXsIPC9NHsGv6mEgfsa5IAhfUR8Lgkw8N%2BqPRiYu7bfhAA5K8i9AWOq60%2BpkFRbUQEdzMCzyGN4kstIjWE5jdCkmk9F%2F1I%2Fs99iYqnWZaukyEIDTKTOt%2FcpMK6XMJMCQtDI9JqUdFoKsAlHrNH%2B8TgOTkKZ4D6q1nI9KhW7zhFqOaO8XC20pFr5rLSYlFBxOtpDEGj%2BssGzq%2F%2Fjxn6vbbwqAuxvdDq9uv2k6WqgPmzKRgPpV9lFH459ePYxutGtdBlKo%2BUbdDw58gJpSldg%2F8J%2BlAJ%2FWCFmdltWVE%2B776HpY4a%2BdWcnkp6%2Fl%2B4e1PrjlD2w0imGfEJYh4Dv7BXznUuc5bbKIorBlBYvqqOXaC1jICwjhdnyrwQ3YOpAbcCamgprSU34f3GEmj16pYW7AB%2FXOu1llN3OVTXzUyKpyTUNQoilNAZQBV5GXgHIDXBVpbslhcJZa7ms8yoRHeVuYAde02pXHuA0xJKJmpwzKogwIHIAX7a0AWXg8%2FEp096853UudNxNlsQZxLs1AwapizX2NrxJOfKnm1etPlIK0m%2BINmF167Pbxlh4RP%2FvNoGigASaHSY0iS3NnSZxHOYjVlp%2F9qLYkV2ObJiOrrckd9sFd79dNHI8SWZNVjufIGY9zfxrBFlPBhErAq82bj5k3TbgV2tHJi52uKdq5UYKnJB%2Fu2Nuk9mgvSSxRgDqeSbZXqVi1k6RaTpJ283ROElgktQfqVexfHT%2BbWcV%2BA0fJUTCx1PKRBsXGvavr0ZeBxVIOnsQP0qwXkg9P%2FJzL3eQI6R4ocH6RD6G%2Bj8YXz%2FB6pfjsSgEPYeh22tn1IjZnjrBekCmeYd%2BNK%2FUYa0NEZ8TATA22VCH4pxhndbtonyZyuBzjAnl8UCXyDZg%2Fp3yVVm3likTDUNWiyHtGa4v6C6lEgx83d9ejh49qRUcZesq1nB367fjq%2FqbSQzc7Zyc%2Fvo5z9q73q9Y5P6xzdpsn9M2G03%2FZzJSbooa4ov5aEENs8bB%2FM5nG1RDuz3%2FvsiU7nHtHKlpSclAxhPbpoooFLJAbDG0NbnhEFwbdeA2XzHOPpUUovUENIfZqTqPHgzNnzUPGz%2BtM0fdHekXf8vzrqRKjf%2B6u7r%2BgIpFUU%2Fka2kStRXxMrKNtsQ6OqUaQWFi6O9NGZlg5V5n%2F25U6%2B8qBH51ylYvGVpyhfcyQD1igBAVsRP5%2FIpFMBMhFUiP57K97JQRdcl5XG9q%2FyMjVfMunXcvuz5TsSQrGxlBfq1jsTLNTxtwpkGgOVaZ5j3M9dZifyjV3ZWSQqgayZM8WAn%2Fd1%2FFSRQlvo9PF6wpYICkPqqy8iaP6RiRSUnmZZZcRLOrguFSZ5t2EboJTRscVSLOC7a0KTfHieDTgXn5EidmHDvanuafXZvaegkaRkZ0pm1bBWLhvvYfRdDLo3aqhE8w9qlLIJdXDGkr%2BqPqNGt39cXDtQ8XB5TWIpIGFdmYMkjJHYknDbElin8nzXtXZqp5FHelQrZg41D5hFSRYIIMMdjKR3bhIc6w%2FPII6K4Z7w5urh4cP17Y%2BIcT5c%2FJ1Ivbk565XuA9LoU4L7UtvO1xda1ggqQh2M2LIJT5VvqtQWU9H0aMFX0xD6i88MlVdYOockoISMB1NywkOWaWrEewNBG7UcubDcqbV3m74ZVClO%2BAwqrRABTLZkMpkkz1ARRTv77ukBmIKATGddnMvEHOoQtlkKlVTIQyusl5CRJA9p%2FaSVSFidy9f2aCzt%2BvGwbxfqEDeEIKZ8mqRdqBge6IS1VTz1yXxAqW6hI%2B1OCkiTlqd0%2BG6ZBqrmNsxfJq4IFNCtBYkp3W3d0uWOKjd2Cqx0DhegoAMhtsncbKNbGWv2vJ7le8wg6CqQypbyoS6xJhUl7YDjVIxrc9crrjycTP5hVXzRJk7w55I4b7j8aRyscChYJzsF4F70cSRPUbjoYmJI6y%2BzL5Rna0CDnFhwLQoQya1t5R%2BiStDGtMkai8R1clXNR%2B3aZfxQv%2FOocgO810lek7YRfG9atPeNoqgcbo%2BiqhIrzKV43TDfCqU98LT8Q9J89UjwTrpDrBSZRtSThzx15p8WYTnuJHI8pttMpzkVoImfwlH6eDt9atKjWuY46wD7Duv08CJe44%2BLqacBIzXvd0%2BISq3kzcarWLp6aX0sMlHCvUctX4g4BPiRk5bcBYSz7tg64jwc47XCgAP6COJjE1PxYhJ7fa89vIe1cu7l8PsTmNf58CDuXlRgewgpLKDhsShbtTuJlIMJYuEMXYf5w6FRHFotH%2FuYVUbRar461fVX%2F2PRzf2N7kGWay0Zeoke0BwQxI6j25IBtDefSDwI%2FFreKM6OOlelmrbJ1P4PbJQSOcOMfNxZVnp7HnduNEsoG0NsZAyCTuCPlFBlbl7JrCEX2UWD2BzFTOlCt1zSubn77M4Tu6pHOgy%2FUpaUz8kXDd5VnrDs5LX2lteWZVWluGh5Cl6BU6wygPVpamZH6499UL6NcIKh8%2F8DNyEEM4S%2Bwuiu22rxEwairilVBS8cJYOstGk%2BlTfzHYPjuG4yIT4xDsOiUdU7LLuDoK5s6Qx5aSw3YRnqHfnRL3bkzKtXXWtq%2B6q%2BNPBvkM8T0VwMG586091M9nkNm9qAjLfe83QJx3aq%2BsJpl3%2FKpISBwHx3Qt56WV%2BlA9LqnLvZoy76j11GcJIwoilCuMXbO0s1fMkeHm5iSN4eUmuIJwrpueYhnrUcqR31xYaT%2F66Njx5wjyqovE4Vyq%2Fvk0ou%2F2qkrpgLk0B9bnVkhNuMki0vKP%2BnPEVjsyMAIchcQ3PGeJwSfIPkjP1Ivqe2TvNtQly5kaiNwyZQ9XB88t326egAMpbtDB4V%2F1kFLpyEV5kb3WJjhHf1OrbMCl0iZb3mfV3DvdXhifugkyizUg9Sn3J7GcvqGWlPznx3Z7iEns485jzqHeNqbdfbScvVPwTnSX%2F%2FyVHoWxDuTV8iQalNl7jDemH%2Bye9kbpKbm4uU1vxdfqzyG%2Bxk97RrpCtuROrvTH95fTmCyLi0LU3eSKL%2BUdbnHhYKNGZepaJ9hvCJ3cuxgt57DUG8ndnCVefOTYM8SvND3uYY8MPv2IGK505BDRwBqoiZ9i1lDiklBDIwAh2FRkhn9K9yakcZFNIZF8w5Z0JxR%2FDLFmpAQ7DLLaBWRqHZpYe56obUHxCwKgvwtRT7%2BSOVKPerYfCKMRvo5foO36YE5u1SDqoSGrkuWxRSa0l7wa5ZV9eTYEVEjgLk5rSrCIrtH8HmQA%2BIhPgUWRCM88ImZ7oVeOHfJriLxLWy8SBZcOikiZMt14mDrxMmIyYVhVZwdCYylkypjzUTCx16QNdJu1P4Q%2F7CGhH6xRG7nvtFgha2ae2ooo84x0XNOGb53%2Fe0DE0oKlXsSOIrnYlRVceo914qnx2qaEX3caqhmpLFF5tA4d0KskhvwVW%2BzFOOIasyHZUzppCqX67lVrTUHcLjIsKn5W3RuVx4bjHngo2XjJ%2FEwKgu4d%2F8eWr1U3%2FtquED3cMoqr7Nk9eNpsnYMvmNkbc6ZTMlnmQONU%2FWIemymihP9Q%2FcaClsmvyd4PKCcXWdn3X0oViq3ZRHBSOjC2vDPhUSbepodhnjT6Va8KZvKKwkg4rQ%2FW8pBcamGPqEbdekEqVEyaQeo%2FH%2FLJ1giWpa29lezfKXpK6ZiwJnMlmOorlqLriSdYcPv9DvWc2yP42DiOxGl8FUjCUv%2FqSq1eFAciGCU5IdZKtHEvUoPTBecKo0VTSt2qs2lCzQolR5ElXyCw3VNLYQb8hAg0rZffa5jicTcevSgEtdnPbQ1qyVovy6LPqihKlValqV1NaG1XlMqHJZworF4csu7xkiwF2yua%2BOhL5wOLOZCjBSgagopZZEun%2BTPUaWCJTNE1M0aqc%2BGlsQTqdsiEdlIeWUyveIGkIVgeDlMh8plA2WMmAIdSpV6fDCiJDZNCimotTt8ZsDo3ZGFelSoK6Nqhdkgd2SRqZoVtJZsjDuXH7qZolSl0tTMFZCFSSJ2pQ98BJ%2F8Do9El1GqkcS%2BSR3bjRUVTQXbdpqmVGqTLDFFCHKhnaYjf%2BXOj%2FKLyAoElmbFqOVI4hanD0wJ7BpEdDVjxUs4xQyxCPvSkJp4u%2FnYw7VOHiNHPIW7i6kp1%2Bmty4k63duCzN2lLlQA3801Q%2FJUNZhxEocc%2BYdzHPpX2CbIEuyDJtt9t8My8TotabF3weebXbtWw7rIJscDEuKplRbteVJg4OrZkwd1TJABi7WwuGwwoG26wFJ7XpK1c2zwi2qhrIj4TI7o4r3c5IJXL%2FkQYTPKLUQJWLkWpsJaNB2HinerN9xXv1GwuNOZNlwDeny0YNN8wlmzNcihccr1Inzanky9H%2FAw%3D%3D#%7B%22pageId%22%3A%22smartticket-bpmn%22%7D) |
| **Explanation document** | [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf) |

| File | What it is |
|---|---|
| [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf) · [.png](docs/business_process/business_process_diagram.png) | Exported diagram: 23 numbered tasks, 6 decisions, CRUD marks on every data activity |
| [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf) | Process definition, actors and responsibilities, data-generating activities (C/R/U per task), one-page process explanation |
| [docs/business_process/business_process_model.drawio](docs/business_process/business_process_model.drawio) | Editable diagram (open in https://app.diagrams.net) |

![Business process diagram](docs/business_process/business_process_diagram.png)

### Phase II: Data Sourcing, Normalisation and Logical Design

| File | What it is |
|---|---|
| [data/raw/](data/raw/) | SeatGeek dataset exactly as downloaded: `venues.csv`, `performers.csv`, `events/` (30 daily files), `event-listings/` (30 daily files), publisher schema and dataset card. Found in Phase 0; stored unchanged. |
| [data/events_all.csv](data/events_all.csv) · [data/event_listings_all.csv](data/event_listings_all.csv) | The daily files joined into one file each, with no values changed |
| [data/dataset_card.md](data/dataset_card.md) | Source, licence, format, size, date collected, what one record represents, and the data-quality counts |
| [docs/design/normalization.md](docs/design/normalization.md) | UNF → 1NF → 2NF → 3NF with real rows, mapping of every raw field, class-demo trace |
| [docs/design/erd.png](docs/design/erd.png) | Final ERD, 16 tables, crow's-foot notation |
| [docs/design/data_dictionary.md](docs/design/data_dictionary.md) | Every column: meaning, key, required, unique; relationships with cardinality and optionality |

**ERD (16 tables, 3NF; updated in Phase IV)**

![SmartTicket ERD](docs/design/erd.png)

### Phase III: Database (PDB) Creation

Oracle Database 21c Enterprise Edition 21.3 (local install, CDB `orcl`).

| Item | Value |
|---|---|
| PDB | `b_25401_fumba_smartticket_db` (open, state saved) |
| Admin user | `fumba_admin`, DBA role, default tablespace `smartticket_data`, temporary `smartticket_temp` |
| Tablespaces | `smartticket_data` 100M → 1G · `smartticket_idx` 50M → 500M · `smartticket_temp` 50M → 500M (all AUTOEXTEND ON NEXT 10M) |
| Archive logging | ARCHIVELOG enabled on the CDB (local install only) |
| EM Express | https://localhost:5501/em |

| File | What it is |
|---|---|
| [database/setup/01_create_pdb.sql](database/setup/01_create_pdb.sql) | Create, open and save the state of the PDB |
| [database/setup/02_create_user.sql](database/setup/02_create_user.sql) | Grant DBA to `fumba_admin`, set the EM Express port, test the connection |
| [database/setup/03_tablespaces.sql](database/setup/03_tablespaces.sql) | Data, index and temporary tablespaces; user defaults and quotas |
| [database/setup/04_archive_log.sql](database/setup/04_archive_log.sql) | Archive log check, why it is a CDB setting, steps to enable it |
| [database/setup/05_verify.sql](database/setup/05_verify.sql) | Verification queries; output in [screenshots/05_verify_output.txt](screenshots/05_verify_output.txt) |
| [screenshots/](screenshots/) | SQL\*Plus, SQL Developer and EM Express screenshots for Tasks 1–5 |

#### Evidence

**Task 1: PDB created, opened and state saved**

![Task 1: create PDB](screenshots/01_task1_create_pdb.png)

**Task 2: connected as fumba_admin to the PDB, with the DBA role**

![Task 2: admin connection](screenshots/02_task2_admin_connection.png)

**Task 3: tablespaces, user defaults and quotas (SQL Developer)**

![Task 3: tablespaces](screenshots/03_task3_tablespaces_sqldeveloper.png)

**Task 4: archive log mode before (NOARCHIVELOG) and after (ARCHIVELOG)**

![Task 4: archive log before](screenshots/04_task4_archivelog_before.jpg)

![Task 4: archive log after](screenshots/04_task4_archivelog_after.png)

**Task 5: EM Express on https://localhost:5501/em as fumba_admin**

![Task 5: EM Express home](screenshots/05_task5_em_express_home.png)

![Task 5: EM Express tablespaces](screenshots/05_task5_em_express_tablespaces.png)

**Task 6: verification output** ([screenshots/05_verify_output.txt](screenshots/05_verify_output.txt))

```text
PDB_NAME                       USERNAME       RUN_AT
------------------------------ -------------- -------------------
B_25401_FUMBA_SMARTTICKET_DB   FUMBA_ADMIN    2026-11-20 19:51:50

NAME                           OPEN_MODE    CREATED
------------------------------ ------------ ----------------
B_25401_FUMBA_SMARTTICKET_DB   READ WRITE   2026-11-20 19:29

USERNAME       DEFAULT_TABLESPACE TEMPORARY_TABLESPACE ACCOUNT_STATUS
-------------- ------------------ -------------------- --------------
FUMBA_ADMIN    SMARTTICKET_DATA   SMARTTICKET_TEMP     OPEN

GRANTED_ROLE
------------
DBA
PDB_DBA

TABLESPACE_NAME    MAX_QUOTA
------------------ ----------
SMARTTICKET_DATA   UNLIMITED
SMARTTICKET_IDX    UNLIMITED

TABLESPACE_NAME    CONTENTS      SIZE_MB AUTO    NEXT_MB     MAX_MB
------------------ ---------- ---------- ---- ---------- ----------
SMARTTICKET_DATA   PERMANENT         100 YES          10       1024
SMARTTICKET_IDX    PERMANENT          50 YES          10        500
SMARTTICKET_TEMP   TEMPORARY          50 YES          10        500

NAME                           LOG_MODE
------------------------------ ------------
ORCL                           ARCHIVELOG

EM_HTTPS_PORT
-------------
         5501
```

### Phases IV–VII

#### Phase IV: Tables, data loading and validation (done)

| File | What it is |
|---|---|
| [docs/design/erd.png](docs/design/erd.png) · [erd.svg](docs/design/erd.svg) | Final ERD and its source |
| [docs/design/data_dictionary.md](docs/design/data_dictionary.md) | Data types, constraints, table reasons, foreign-key decisions, indexes |
| [database/ddl/](database/ddl/) | 01 tables · 02 constraints · 03 indexes · 04 views |
| [database/dml/](database/dml/) | 05 staging load · 06 cleaning · 07 table load |
| [database/tests/](database/tests/) | 08 constraint tests · 09 delete rules · 10 validation |
| [queries/](queries/) | Joins, GROUP BY, subqueries, views, execution plan |

To run everything, from the repository root:

```text
sqlplus fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db @database/run_phase4.sql
```

Script 05 creates the directory objects `ST_DATA` and `ST_RAW`, which must point to the `data` and `data\raw` folders of your local copy (the scripts assume `C:\fumba_25401_smartTicket`). Screenshots of every test and query, each showing the PDB name, are in `screenshots/`.

**Result:** 16 tables, 153 named constraints (all enabled and validated), 42 indexes, 4 views. Row counts: venues 197, events 1,370, tickets 13,529, customers 500, bookings 600, payments 530. All 18 foreign-key orphan checks return 0, and all 13 constraint tests and 5 delete-rule tests behave as designed.

#### Evidence

![Phase IV screenshot 1](screenshots/phase4_index.png)

![Phase IV screenshot 2](screenshots/phase4_2.png)

![Phase IV screenshot 3](screenshots/phase4_3.png)

#### Phase V: PL/SQL Development (done)

| File | What it is |
|---|---|
| [plsql/packages/01_pkg_ticketing.sql](plsql/packages/01_pkg_ticketing.sql) | Booking, payment and cancellation package (spec + body) |
| [plsql/packages/02_pkg_gate.sql](plsql/packages/02_pkg_gate.sql) | Gate scanning and entry validation package (spec + body) |
| [plsql/packages/03_pkg_reports.sql](plsql/packages/03_pkg_reports.sql) | Analytics package: revenue rank, daily trend, running totals (spec + body) |
| [plsql/procedures/](plsql/procedures/) | `sp_book_tickets`, `sp_record_payment`, `sp_cancel_booking`, `sp_scan_ticket`, `sp_release_expired_holds` |
| [plsql/functions/](plsql/functions/) | `fn_booking_total`, `fn_available_seats`, `fn_occupancy_pct`, `fn_customer_ticket_count` |
| [plsql/analytics/](plsql/analytics/) | Five standalone analytics queries (window functions) |
| [tests/01_plsql_tests.sql](tests/01_plsql_tests.sql) | End-to-end test: book → pay → scan → cancel |
| [database/run_phase5.sql](database/run_phase5.sql) | Master runner: compiles all Phase V objects in order |

To run everything, from the repository root:

```text
sqlplus fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db @database/run_phase5.sql
```

---

### Phase V — Package source code and explanations

#### `pkg_ticketing` — booking, payment and cancellation

**What it does:** groups all transactional logic for the ticket sales lifecycle. The spec exposes two constants (`c_max_tickets = 6`, `c_hold_minutes = 15`), four named exceptions, three procedures and two functions. The body keeps a private `p_log_audit` procedure that writes to `AUDIT_LOG` using an autonomous transaction so that denied-attempt log entries survive a rollback.

**Public interface**

| Name | Type | Purpose |
|---|---|---|
| `book_tickets` | Procedure | Validates the event is open and the customer is under the 6-ticket limit, then locks each seat with `SELECT … FOR UPDATE NOWAIT`, marks it `HELD`, inserts a `BOOKING_ITEMS` row and creates a `PENDING` booking with a 15-minute hold expiry |
| `record_payment` | Procedure | Checks the booking is still `PENDING`, calls `booking_total` to get the expected amount, rejects the payment if it does not match, then inserts a `COMPLETED` payment, sets the booking to `CONFIRMED` and marks all tickets `SOLD` |
| `cancel_booking` | Procedure | Works on `PENDING` or `CONFIRMED` bookings; releases seats back to `AVAILABLE`, sets the booking to `CANCELLED` and flags any completed payment as `REFUND_PENDING` |
| `booking_total` | Function | Returns `SUM(price_paid_rwf)` from `BOOKING_ITEMS` for the given booking |
| `customer_ticket_count` | Function | Counts active (`PENDING`/`CONFIRMED`) tickets a customer already holds for an event; used by the anti-scalping check |

```sql
-- ── Package spec ─────────────────────────────────────────────────────────────
CREATE OR REPLACE PACKAGE pkg_ticketing AS

    c_max_tickets   CONSTANT NUMBER := 6;
    c_hold_minutes  CONSTANT NUMBER := 15;

    e_seat_unavailable  EXCEPTION;
    e_limit_exceeded    EXCEPTION;
    e_event_closed      EXCEPTION;
    e_payment_mismatch  EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_seat_unavailable, -20001);
    PRAGMA EXCEPTION_INIT(e_limit_exceeded,   -20002);
    PRAGMA EXCEPTION_INIT(e_event_closed,     -20003);
    PRAGMA EXCEPTION_INIT(e_payment_mismatch, -20005);

    PROCEDURE book_tickets (
        p_customer_id  IN  customers.customer_id%TYPE,
        p_event_id     IN  events.event_id%TYPE,
        p_ticket_ids   IN  SYS.ODCINUMBERLIST,
        p_booking_id   OUT bookings.booking_id%TYPE
    );

    PROCEDURE record_payment (
        p_booking_id        IN  bookings.booking_id%TYPE,
        p_method            IN  payments.method%TYPE,
        p_amount_rwf        IN  payments.amount_rwf%TYPE,
        p_payment_reference IN  payments.payment_reference%TYPE,
        p_payment_id        OUT payments.payment_id%TYPE
    );

    PROCEDURE cancel_booking (
        p_booking_id IN bookings.booking_id%TYPE
    );

    FUNCTION booking_total (
        p_booking_id IN bookings.booking_id%TYPE
    ) RETURN NUMBER;

    FUNCTION customer_ticket_count (
        p_customer_id IN customers.customer_id%TYPE,
        p_event_id    IN events.event_id%TYPE
    ) RETURN NUMBER;

END pkg_ticketing;
/

-- ── Package body ─────────────────────────────────────────────────────────────
CREATE OR REPLACE PACKAGE BODY pkg_ticketing AS

    -- Private: write one audit row using an autonomous transaction
    PROCEDURE p_log_audit (
        p_action  IN audit_log.action_type%TYPE,
        p_table   IN audit_log.table_name%TYPE,
        p_key     IN audit_log.record_key%TYPE,
        p_status  IN audit_log.action_status%TYPE,
        p_msg     IN audit_log.message%TYPE
    ) AS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
        VALUES (p_action, p_table, p_key, p_status, p_msg);
        COMMIT;
    END p_log_audit;

    PROCEDURE book_tickets (
        p_customer_id  IN  customers.customer_id%TYPE,
        p_event_id     IN  events.event_id%TYPE,
        p_ticket_ids   IN  SYS.ODCINUMBERLIST,
        p_booking_id   OUT bookings.booking_id%TYPE
    ) AS
        v_event_status  events.status%TYPE;
        v_start_dt      events.start_datetime_utc%TYPE;
        v_ticket_status tickets.status%TYPE;
        v_tier_id       sections.tier_id%TYPE;
        v_price         event_prices.price_rwf%TYPE;
        v_existing_cnt  NUMBER;
    BEGIN
        SELECT status, start_datetime_utc
        INTO   v_event_status, v_start_dt
        FROM   events WHERE event_id = p_event_id;

        IF v_event_status IN ('CANCELLED','COMPLETED') OR v_start_dt <= SYSTIMESTAMP THEN
            p_log_audit('BOOK','BOOKINGS', TO_CHAR(p_event_id), 'DENIED', 'Event closed');
            RAISE_APPLICATION_ERROR(-20003, 'Event is cancelled or has already started');
        END IF;

        SELECT COUNT(*) INTO v_existing_cnt
        FROM   booking_items bi
        JOIN   bookings b ON b.booking_id = bi.booking_id
        JOIN   tickets  t ON t.ticket_id  = bi.ticket_id
        WHERE  b.customer_id = p_customer_id
        AND    t.event_id    = p_event_id
        AND    b.status IN ('PENDING','CONFIRMED');

        IF v_existing_cnt + p_ticket_ids.COUNT > c_max_tickets THEN
            p_log_audit('BOOK','BOOKINGS', TO_CHAR(p_customer_id), 'DENIED', 'Ticket limit exceeded');
            RAISE_APPLICATION_ERROR(-20002,
                'Adding ' || p_ticket_ids.COUNT || ' ticket(s) would exceed the limit of ' || c_max_tickets);
        END IF;

        INSERT INTO bookings (customer_id, hold_expires_at)
        VALUES (p_customer_id, SYSTIMESTAMP + INTERVAL '1' MINUTE * c_hold_minutes)
        RETURNING booking_id INTO p_booking_id;

        FOR i IN 1 .. p_ticket_ids.COUNT LOOP
            SELECT t.status, s.tier_id
            INTO   v_ticket_status, v_tier_id
            FROM   tickets t JOIN sections s ON s.section_id = t.section_id
            WHERE  t.ticket_id = p_ticket_ids(i)
            FOR UPDATE NOWAIT;

            IF v_ticket_status <> 'AVAILABLE' THEN
                p_log_audit('BOOK','TICKETS', TO_CHAR(p_ticket_ids(i)), 'DENIED', 'Seat unavailable');
                RAISE_APPLICATION_ERROR(-20001, 'Seat ' || p_ticket_ids(i) || ' is not available');
            END IF;

            SELECT price_rwf INTO v_price
            FROM   event_prices WHERE event_id = p_event_id AND tier_id = v_tier_id;

            UPDATE tickets SET status = 'HELD' WHERE ticket_id = p_ticket_ids(i);

            INSERT INTO booking_items (booking_id, ticket_id, price_paid_rwf)
            VALUES (p_booking_id, p_ticket_ids(i), v_price);
        END LOOP;

        p_log_audit('BOOK','BOOKINGS', TO_CHAR(p_booking_id), 'ALLOWED',
                    p_ticket_ids.COUNT || ' seat(s) held');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' created.');
    EXCEPTION
        WHEN e_seat_unavailable OR e_limit_exceeded OR e_event_closed THEN
            ROLLBACK; RAISE;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'book_tickets failed: ' || SQLERRM);
    END book_tickets;

    PROCEDURE record_payment (
        p_booking_id        IN  bookings.booking_id%TYPE,
        p_method            IN  payments.method%TYPE,
        p_amount_rwf        IN  payments.amount_rwf%TYPE,
        p_payment_reference IN  payments.payment_reference%TYPE,
        p_payment_id        OUT payments.payment_id%TYPE
    ) AS
        v_status bookings.status%TYPE;
        v_total  NUMBER;
    BEGIN
        SELECT status INTO v_status FROM bookings
        WHERE booking_id = p_booking_id FOR UPDATE NOWAIT;

        IF v_status <> 'PENDING' THEN
            RAISE_APPLICATION_ERROR(-20005, 'Booking ' || p_booking_id || ' is not PENDING');
        END IF;

        v_total := booking_total(p_booking_id);

        IF p_amount_rwf <> v_total THEN
            p_log_audit('PAYMENT','PAYMENTS', TO_CHAR(p_booking_id), 'DENIED',
                        'Mismatch: paid=' || p_amount_rwf || ' total=' || v_total);
            RAISE_APPLICATION_ERROR(-20005,
                'Amount ' || p_amount_rwf || ' does not match total ' || v_total);
        END IF;

        INSERT INTO payments (booking_id, method, amount_rwf, payment_reference, status)
        VALUES (p_booking_id, p_method, p_amount_rwf, p_payment_reference, 'COMPLETED')
        RETURNING payment_id INTO p_payment_id;

        UPDATE bookings SET status = 'CONFIRMED' WHERE booking_id = p_booking_id;
        UPDATE tickets SET status = 'SOLD'
        WHERE  ticket_id IN (SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id);

        p_log_audit('PAYMENT','PAYMENTS', TO_CHAR(p_payment_id), 'ALLOWED', 'Payment confirmed');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Payment ' || p_payment_id || ' confirmed.');
    EXCEPTION
        WHEN e_payment_mismatch THEN ROLLBACK; RAISE;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'record_payment failed: ' || SQLERRM);
    END record_payment;

    PROCEDURE cancel_booking (
        p_booking_id IN bookings.booking_id%TYPE
    ) AS
        v_status   bookings.status%TYPE;
        v_released NUMBER;
    BEGIN
        SELECT status INTO v_status FROM bookings
        WHERE booking_id = p_booking_id FOR UPDATE NOWAIT;

        IF v_status NOT IN ('PENDING','CONFIRMED') THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Booking ' || p_booking_id || ' cannot be cancelled (status: ' || v_status || ')');
        END IF;

        UPDATE tickets SET status = 'AVAILABLE'
        WHERE  ticket_id IN (SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id)
        AND    status IN ('HELD','SOLD');
        v_released := SQL%ROWCOUNT;

        UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = p_booking_id;
        UPDATE payments SET status = 'REFUND_PENDING'
        WHERE  booking_id = p_booking_id AND status = 'COMPLETED';

        p_log_audit('CANCEL','BOOKINGS', TO_CHAR(p_booking_id), 'ALLOWED',
                    v_released || ' seat(s) released');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' cancelled.');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'cancel_booking failed: ' || SQLERRM);
    END cancel_booking;

    FUNCTION booking_total (
        p_booking_id IN bookings.booking_id%TYPE
    ) RETURN NUMBER AS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(price_paid_rwf), 0) INTO v_total
        FROM   booking_items WHERE booking_id = p_booking_id;
        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'booking_total failed: ' || SQLERRM);
    END booking_total;

    FUNCTION customer_ticket_count (
        p_customer_id IN customers.customer_id%TYPE,
        p_event_id    IN events.event_id%TYPE
    ) RETURN NUMBER AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   booking_items bi
        JOIN   bookings b ON b.booking_id = bi.booking_id
        JOIN   tickets  t ON t.ticket_id  = bi.ticket_id
        WHERE  b.customer_id = p_customer_id
        AND    t.event_id    = p_event_id
        AND    b.status IN ('PENDING','CONFIRMED');
        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'customer_ticket_count failed: ' || SQLERRM);
    END customer_ticket_count;

END pkg_ticketing;
/
```

---

#### `pkg_gate` — gate scanning and entry validation

**What it does:** handles the physical gate check-in. `scan_ticket` locks the ticket row, rejects it if it is already `USED` or not `SOLD`, otherwise marks it `USED` and inserts an `ADMITTED` row in `GATE_SCANS`. Every denial (duplicate scan, wrong status) is also recorded in `GATE_SCANS` before the error is raised, so the security log is always complete. `last_scan_result` is a read-only helper that returns the most recent scan outcome for a ticket.

**Public interface**

| Name | Type | Purpose |
|---|---|---|
| `scan_ticket` | Procedure | Admits a `SOLD` ticket once; logs `DENIED` with a reason for any other status |
| `last_scan_result` | Function | Returns the latest `scan_result` (`ADMITTED` / `DENIED`) for a ticket, or `NULL` if never scanned |

```sql
CREATE OR REPLACE PACKAGE pkg_gate AS

    e_already_scanned EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_already_scanned, -20004);

    PROCEDURE scan_ticket (
        p_ticket_id IN  tickets.ticket_id%TYPE,
        p_gate_code IN  gate_scans.gate_code%TYPE,
        p_scan_id   OUT gate_scans.scan_id%TYPE
    );

    FUNCTION last_scan_result (
        p_ticket_id IN tickets.ticket_id%TYPE
    ) RETURN gate_scans.scan_result%TYPE;

END pkg_gate;
/

CREATE OR REPLACE PACKAGE BODY pkg_gate AS

    PROCEDURE scan_ticket (
        p_ticket_id IN  tickets.ticket_id%TYPE,
        p_gate_code IN  gate_scans.gate_code%TYPE,
        p_scan_id   OUT gate_scans.scan_id%TYPE
    ) AS
        v_status tickets.status%TYPE;
    BEGIN
        SELECT status INTO v_status FROM tickets
        WHERE ticket_id = p_ticket_id FOR UPDATE NOWAIT;

        IF v_status = 'USED' THEN
            INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
            VALUES (p_ticket_id, p_gate_code, 'DENIED', 'ALREADY_USED')
            RETURNING scan_id INTO p_scan_id;
            COMMIT;
            RAISE_APPLICATION_ERROR(-20004, 'Ticket ' || p_ticket_id || ' already used');
        END IF;

        IF v_status <> 'SOLD' THEN
            INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
            VALUES (p_ticket_id, p_gate_code, 'DENIED', 'NOT_SOLD')
            RETURNING scan_id INTO p_scan_id;
            COMMIT;
            RAISE_APPLICATION_ERROR(-20004,
                'Ticket ' || p_ticket_id || ' status is ' || v_status);
        END IF;

        UPDATE tickets SET status = 'USED' WHERE ticket_id = p_ticket_id;

        INSERT INTO gate_scans (ticket_id, gate_code, scan_result)
        VALUES (p_ticket_id, p_gate_code, 'ADMITTED')
        RETURNING scan_id INTO p_scan_id;

        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Ticket ' || p_ticket_id || ' ADMITTED at ' || p_gate_code);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'Ticket ' || p_ticket_id || ' not found');
        WHEN e_already_scanned THEN RAISE;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'scan_ticket failed: ' || SQLERRM);
    END scan_ticket;

    FUNCTION last_scan_result (
        p_ticket_id IN tickets.ticket_id%TYPE
    ) RETURN gate_scans.scan_result%TYPE AS
        v_result gate_scans.scan_result%TYPE;
    BEGIN
        SELECT scan_result INTO v_result
        FROM   gate_scans
        WHERE  ticket_id = p_ticket_id
        AND    scanned_at = (SELECT MAX(scanned_at) FROM gate_scans WHERE ticket_id = p_ticket_id);
        RETURN v_result;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'last_scan_result failed: ' || SQLERRM);
    END last_scan_result;

END pkg_gate;
/
```

---

#### `pkg_reports` — analytics

**What it does:** provides three reporting procedures and one pipelined function, all using advanced SQL features. `print_event_revenue_rank` uses an explicit cursor with the `RANK()` window function to list events at a venue ordered by confirmed revenue. `print_daily_sales_trend` uses `BULK COLLECT` and the `LAG()` window function to show day-over-day sales change. `print_running_revenue` uses `BULK COLLECT` with a `SUM() OVER (… ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` frame to produce a running total. `get_event_sales` is a pipelined function that returns a table of sales rows for a given event, usable directly in a `SELECT` statement.

**Public interface**

| Name | Type | Purpose |
|---|---|---|
| `print_event_revenue_rank` | Procedure | Prints events at a venue ranked by confirmed revenue using `RANK()` |
| `print_daily_sales_trend` | Procedure | Prints daily ticket sales with previous-day comparison using `LAG()` and `BULK COLLECT` |
| `print_running_revenue` | Procedure | Prints each payment with a running cumulative total using a window frame and `BULK COLLECT` |
| `get_event_sales` | Pipelined function | Returns sold-ticket count and confirmed revenue for an event; callable as `SELECT * FROM TABLE(pkg_reports.get_event_sales(:id))` |

```sql
CREATE OR REPLACE PACKAGE pkg_reports AS

    TYPE t_event_sales_row IS RECORD (
        event_id    events.event_id%TYPE,
        event_name  events.event_name%TYPE,
        tickets_sold NUMBER,
        revenue_rwf  NUMBER
    );
    TYPE t_event_sales_tab IS TABLE OF t_event_sales_row;

    PROCEDURE print_event_revenue_rank (p_venue_id IN venues.venue_id%TYPE);
    PROCEDURE print_daily_sales_trend;
    PROCEDURE print_running_revenue;
    FUNCTION  get_event_sales (p_event_id IN events.event_id%TYPE)
              RETURN t_event_sales_tab PIPELINED;

END pkg_reports;
/

CREATE OR REPLACE PACKAGE BODY pkg_reports AS

    PROCEDURE print_event_revenue_rank (p_venue_id IN venues.venue_id%TYPE) AS
        CURSOR cur_rank IS
            SELECT e.event_name,
                   SUM(bi.price_paid_rwf)                             AS revenue,
                   RANK() OVER (ORDER BY SUM(bi.price_paid_rwf) DESC) AS rev_rank
            FROM   bookings      b
            JOIN   booking_items bi ON bi.booking_id = b.booking_id
            JOIN   tickets       t  ON t.ticket_id   = bi.ticket_id
            JOIN   events        e  ON e.event_id    = t.event_id
            WHERE  e.venue_id = p_venue_id
            AND    b.status   = 'CONFIRMED'
            GROUP  BY e.event_id, e.event_name
            ORDER  BY rev_rank;
    BEGIN
        DBMS_OUTPUT.PUT_LINE(RPAD('Rank',6) || RPAD('Revenue (RWF)',18) || 'Event');
        FOR rec IN cur_rank LOOP
            DBMS_OUTPUT.PUT_LINE(RPAD(rec.rev_rank,6) ||
                                 RPAD(rec.revenue,18) ||
                                 rec.event_name);
        END LOOP;
    END print_event_revenue_rank;

    PROCEDURE print_daily_sales_trend AS
        TYPE t_row IS RECORD (
            sale_date   DATE,
            daily_sales NUMBER,
            prev_sales  NUMBER,
            change_pct  NUMBER
        );
        TYPE t_tab IS TABLE OF t_row;
        v_data t_tab;
    BEGIN
        SELECT TRUNC(p.paid_at),
               COUNT(*),
               LAG(COUNT(*)) OVER (ORDER BY TRUNC(p.paid_at)),
               ROUND((COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY TRUNC(p.paid_at)))
                     / NULLIF(LAG(COUNT(*)) OVER (ORDER BY TRUNC(p.paid_at)),0) * 100, 1)
        BULK COLLECT INTO v_data
        FROM   payments p
        WHERE  p.status = 'COMPLETED'
        GROUP  BY TRUNC(p.paid_at)
        ORDER  BY 1;

        DBMS_OUTPUT.PUT_LINE(RPAD('Date',14) || RPAD('Sales',10) ||
                             RPAD('Prev',10) || 'Change %');
        FOR i IN 1 .. v_data.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(TO_CHAR(v_data(i).sale_date,'YYYY-MM-DD'),14) ||
                RPAD(v_data(i).daily_sales,10) ||
                RPAD(NVL(TO_CHAR(v_data(i).prev_sales),'—'),10) ||
                NVL(TO_CHAR(v_data(i).change_pct),'—'));
        END LOOP;
    END print_daily_sales_trend;

    PROCEDURE print_running_revenue AS
        TYPE t_row IS RECORD (
            paid_at       DATE,
            amount_rwf    payments.amount_rwf%TYPE,
            running_total NUMBER
        );
        TYPE t_tab IS TABLE OF t_row;
        v_data t_tab;
    BEGIN
        SELECT TRUNC(paid_at),
               amount_rwf,
               SUM(amount_rwf) OVER (ORDER BY paid_at
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        BULK COLLECT INTO v_data
        FROM   payments
        WHERE  status = 'COMPLETED'
        ORDER  BY paid_at;

        DBMS_OUTPUT.PUT_LINE(RPAD('Date',14) || RPAD('Amount',16) || 'Running Total');
        FOR i IN 1 .. v_data.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(TO_CHAR(v_data(i).paid_at,'YYYY-MM-DD'),14) ||
                RPAD(v_data(i).amount_rwf,16) ||
                v_data(i).running_total);
        END LOOP;
    END print_running_revenue;

    FUNCTION get_event_sales (p_event_id IN events.event_id%TYPE)
    RETURN t_event_sales_tab PIPELINED AS
        TYPE t_raw IS TABLE OF t_event_sales_row;
        v_rows t_raw;
    BEGIN
        SELECT t.event_id,
               e.event_name,
               COUNT(CASE WHEN t.status IN ('SOLD','USED') THEN 1 END),
               SUM(CASE WHEN b.status = 'CONFIRMED' THEN bi.price_paid_rwf ELSE 0 END)
        BULK COLLECT INTO v_rows
        FROM   tickets       t
        JOIN   events        e  ON e.event_id   = t.event_id
        LEFT JOIN booking_items bi ON bi.ticket_id = t.ticket_id
        LEFT JOIN bookings      b  ON b.booking_id = bi.booking_id
        WHERE  t.event_id = p_event_id
        GROUP  BY t.event_id, e.event_name;

        FOR i IN 1 .. v_rows.COUNT LOOP
            PIPE ROW(v_rows(i));
        END LOOP;
    END get_event_sales;

END pkg_reports;
/
```

---

#### Phase VI: Advanced Programming and Auditing (done)

| File | What it is |
|---|---|
| [plsql/triggers/01_fn_is_restricted_day.sql](plsql/triggers/01_fn_is_restricted_day.sql) | Function: returns TRUE on weekdays (Mon–Fri) or public holidays in the upcoming month |
| [plsql/triggers/02_trg_restrict_bookings.sql](plsql/triggers/02_trg_restrict_bookings.sql) | Simple BEFORE trigger: blocks INSERT/UPDATE/DELETE on BOOKINGS on restricted days |
| [plsql/triggers/03_trg_restrict_tickets.sql](plsql/triggers/03_trg_restrict_tickets.sql) | Simple BEFORE trigger: blocks INSERT/UPDATE/DELETE on TICKETS on restricted days |
| [plsql/triggers/04_trg_restrict_payments.sql](plsql/triggers/04_trg_restrict_payments.sql) | Simple BEFORE trigger: blocks INSERT/UPDATE/DELETE on PAYMENTS on restricted days |
| [plsql/triggers/05_trg_audit_compound.sql](plsql/triggers/05_trg_audit_compound.sql) | Compound trigger on BOOKINGS: collects all row changes and writes them to AUDIT_LOG in one autonomous transaction after the statement |
| [plsql/triggers/06_security_roles.sql](plsql/triggers/06_security_roles.sql) | Roles `st_app_role` and `st_report_role`, read-only user `st_reporter`, SQL-injection notes |
| [queries/06_audit_log_queries.sql](queries/06_audit_log_queries.sql) | Six audit log queries: full log, denied only, counts per table, daily denied trend, restriction denials, activity by user |
| [tests/02_phase6_tests.sql](tests/02_phase6_tests.sql) | Phase VI tests: restriction rule, audit logging, security, SQL-injection prevention |
| [trace/README.md](trace/README.md) | TKPROF instructions, trace file locations, comparison table for TX1 vs TX2 |
| [trace/trace_tx1_book.sql](trace/trace_tx1_book.sql) | Traced transaction 1: `pkg_ticketing.book_tickets` |
| [trace/trace_tx2_report.sql](trace/trace_tx2_report.sql) | Traced transaction 2: `pkg_reports.print_event_revenue_rank` |
| [database/run_phase6.sql](database/run_phase6.sql) | Master runner: compiles all Phase VI objects in order |

To run everything, from the repository root:

```text
sqlplus fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db @database/run_phase6.sql
```

---

### Phase VI — Source code and explanations

#### `fn_is_restricted_day` — weekday / holiday check

**What it does:** returns `TRUE` when the given date (default `TRUNC(SYSDATE)`) is a Monday–Friday **or** falls on a public holiday stored in `PUBLIC_HOLIDAYS` within the current or next calendar month. All three restriction triggers call this function before allowing any DML.

The weekday check uses ISO-week arithmetic (`MOD(date - TRUNC(date,'IW'), 7)`) which is NLS-independent: 0 = Monday … 4 = Friday are restricted, 5 = Saturday and 6 = Sunday are allowed. The holiday window is `TRUNC(SYSDATE,'MM')` to `LAST_DAY(ADD_MONTHS(TRUNC(SYSDATE,'MM'),1))`, so it rolls forward automatically at month-end.

```sql
CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN BOOLEAN
AS
    v_day_of_week  NUMBER;
    v_holiday_cnt  NUMBER;
BEGIN
    v_day_of_week := MOD(TRUNC(p_check_date) - TRUNC(p_check_date,'IW'), 7);
    IF v_day_of_week BETWEEN 0 AND 4 THEN
        RETURN TRUE;
    END IF;

    SELECT COUNT(*) INTO v_holiday_cnt
    FROM   public_holidays
    WHERE  holiday_date = TRUNC(p_check_date)
    AND    holiday_date >= TRUNC(p_check_date, 'MM')
    AND    holiday_date <= LAST_DAY(ADD_MONTHS(TRUNC(p_check_date, 'MM'), 1));

    RETURN v_holiday_cnt > 0;
EXCEPTION
    WHEN OTHERS THEN RETURN TRUE;
END fn_is_restricted_day;
/
```

---

#### Simple restriction triggers (`trg_restrict_bookings`, `trg_restrict_tickets`, `trg_restrict_payments`)

**What they do:** each is a `BEFORE INSERT OR UPDATE OR DELETE FOR EACH ROW` trigger on its table. When `fn_is_restricted_day` returns `TRUE`, the trigger:
1. Writes a `DENIED` row to `AUDIT_LOG` using a nested autonomous transaction (so the log entry survives the rollback of the main statement).
2. Raises `ORA-20010` with a clear message.

```sql
CREATE OR REPLACE TRIGGER trg_restrict_bookings
BEFORE INSERT OR UPDATE OR DELETE ON bookings
FOR EACH ROW
DECLARE
    v_op  VARCHAR2(6);
    v_key VARCHAR2(100);
BEGIN
    IF fn_is_restricted_day(TRUNC(SYSDATE)) THEN
        v_op  := CASE WHEN INSERTING THEN 'INSERT'
                      WHEN UPDATING THEN 'UPDATE'
                      ELSE 'DELETE' END;
        v_key := CASE WHEN INSERTING THEN 'new'
                      ELSE TO_CHAR(:OLD.booking_id) END;
        DECLARE
            PRAGMA AUTONOMOUS_TRANSACTION;
        BEGIN
            INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
            VALUES (v_op, 'BOOKINGS', v_key, 'DENIED',
                    'DML blocked: weekday or public holiday (' ||
                    TO_CHAR(SYSDATE,'YYYY-MM-DD DY') || ')');
            COMMIT;
        END;
        RAISE_APPLICATION_ERROR(-20010,
            'DML on BOOKINGS is not allowed on weekdays or public holidays.');
    END IF;
END trg_restrict_bookings;
/
```

*(Identical pattern for `trg_restrict_tickets` and `trg_restrict_payments`.)*

---

#### `trg_audit_bookings_compound` — compound audit trigger

**Why a compound trigger?** A simple `FOR EACH ROW` trigger cannot read the table it is defined on when the same statement modifies multiple rows — Oracle raises `ORA-04091 (mutating table)`. A compound trigger solves this by splitting work across timing points: the `BEFORE EACH ROW` section collects changed rows into a PL/SQL collection (no table read needed), and the `AFTER STATEMENT` section writes all collected rows to `AUDIT_LOG` in one autonomous transaction after the table is no longer mutating.

**How denied attempts survive a rollback:** the `AFTER STATEMENT` section uses `PRAGMA AUTONOMOUS_TRANSACTION` and issues its own `COMMIT`. This commit is independent of the main transaction, so even if the main DML is rolled back the audit row is already persisted.

```sql
CREATE OR REPLACE TRIGGER trg_audit_bookings_compound
FOR INSERT OR UPDATE OR DELETE ON bookings
COMPOUND TRIGGER

    TYPE t_audit_row IS RECORD (
        action_type   VARCHAR2(6),
        record_key    VARCHAR2(100),
        action_status VARCHAR2(7),
        message       VARCHAR2(4000)
    );
    TYPE t_audit_tab IS TABLE OF t_audit_row INDEX BY PLS_INTEGER;
    g_rows t_audit_tab;
    g_idx  PLS_INTEGER := 0;

    BEFORE EACH ROW IS
        v_op  VARCHAR2(6);
        v_key VARCHAR2(100);
        v_msg VARCHAR2(4000);
    BEGIN
        v_op  := CASE WHEN INSERTING THEN 'INSERT'
                      WHEN UPDATING THEN 'UPDATE'
                      ELSE 'DELETE' END;
        v_key := CASE WHEN INSERTING THEN 'new'
                      ELSE TO_CHAR(:OLD.booking_id) END;
        IF INSERTING THEN
            v_msg := 'Booking created for customer ' || :NEW.customer_id;
        ELSIF UPDATING THEN
            v_msg := 'Booking ' || :OLD.booking_id ||
                     ' status: ' || :OLD.status || ' -> ' || :NEW.status;
        ELSE
            v_msg := 'Booking ' || :OLD.booking_id || ' deleted';
        END IF;
        g_idx := g_idx + 1;
        g_rows(g_idx).action_type   := v_op;
        g_rows(g_idx).record_key    := v_key;
        g_rows(g_idx).action_status := 'ALLOWED';
        g_rows(g_idx).message       := v_msg;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        FOR i IN 1 .. g_idx LOOP
            INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
            VALUES (g_rows(i).action_type, 'BOOKINGS',
                    g_rows(i).record_key, g_rows(i).action_status, g_rows(i).message);
        END LOOP;
        COMMIT;
        g_rows.DELETE;
        g_idx := 0;
    END AFTER STATEMENT;

END trg_audit_bookings_compound;
/
```



---

#### Phase VII: Documentation, Innovation and Final Presentation

| File | What it is |
|---|---|
| [docs/presentation/FUMBA_25401_SmartTicket_Final.pptx](docs/presentation/FUMBA_25401_SmartTicket_Final.pptx) · [.pdf](docs/presentation/FUMBA_25401_SmartTicket_Final.pdf) | Final presentation: full project from Phase 0 to VII |
| [docs/presentation/SmartTicket_Capstone.pptx](docs/presentation/SmartTicket_Capstone.pptx) | Capstone presentation slides |
| [docs/presentation/SmartTicket_Report.docx](docs/presentation/SmartTicket_Report.docx) · [.pdf](docs/presentation/SmartTicket_Report.pdf) | Final project report |
| [innovation/README.md](innovation/README.md) | Dashboard documentation: connection details, tables loaded, pages, screenshots, innovation rationale |
| [innovation/SmartTicket_Dashboard.pbix](innovation/SmartTicket_Dashboard.pbix) | Power BI Desktop file |
| [screenshots/powerbi_revenue_per_event.png](screenshots/powerbi_revenue_per_event.png) | Dashboard chart: confirmed revenue per booking |
| [screenshots/powerbi_payments_by_booking.png](screenshots/powerbi_payments_by_booking.png) | Dashboard chart: payment amount per booking reference |

#### Phase VII: Innovation — Live Power BI Dashboard

The dashboard connects Power BI Desktop to the Oracle PDB via ODBC and visualises live data from the SmartTicket database.

**Chart 4: Revenue per event** — confirmed payment totals (RWF) per booking, showing which bookings generated the most revenue.

![Revenue per event](screenshots/powerbi_revenue_per_event.png)

**Chart 5: Payments by booking** — payment reference and amount per booking, giving a full breakdown of all completed transactions.

![Payments by booking](screenshots/powerbi_payments_by_booking.png)

---

## 1. Problem statement

Rwanda's events sector is growing fast. MICE revenue reached **US$95 million in 2023, 48% more than in 2022** (Kagina, 2024), and venues such as BK Arena, Amahoro Stadium and the Kigali Convention Centre now host concerts, matches and conferences every month. Ticketing has not kept up:

- **Scalping and bulk buying.** Brokers buy many cheap seats early and resell them at higher prices (Courty, 2003). This rent-seeking wastes about a third of the efficiency gain that resale can create (Leslie & Sorensen, 2014).
- **Fake and duplicate tickets.** The same seat can be sold twice, or a screenshot of one QR code can be used by several people at the gate (Rafati Niya et al., 2022).
- **No transparency.** Local platforms are closed products. Organisers see only total sales, not live occupancy, denied fraud attempts or an audit trail of who changed what.

There is no open, rule-enforcing database that guarantees **one seat → one sale → one entry** and reports it live.

### Rwanda setting

SmartTicket is built for Rwanda: prices in RWF, MoMo as the default payment method, Kigali time, the provinces and Kigali City as customer regions, and Rwandan public holidays. The SeatGeek dataset supplies real venue, section and seat structures. Events at BK Arena, Amahoro Stadium and the Kigali Convention Centre, with their seats, customers and sales, are **sample data** for testing, with venue ids from 9000001 and event ids from 99000001.

## 2. Objectives

**Main objective:** design and implement an Oracle database with PL/SQL that sells, validates and reports event tickets in real time, and that prevents double sales, scalping and fraudulent entry.

**Specific objectives**
1. Normalise the real SeatGeek events dataset into 3NF tables and load **1,364 events, 194 venues and the 11,129 distinct seat positions named in the listings** (most of the 30,000 listings hide seat numbers) (see the [dataset card](data/dataset_card.md) for exact counts).
2. Build a PL/SQL package that **books, pays for and cancels** tickets, with full exception handling.
3. Enforce anti-fraud business rules with **triggers**: no double sale, a maximum of 6 tickets per customer per event, single-use gate entry, and no booking after the event has started.
4. **Audit** every data change and every denied attempt, and apply the Phase VI weekday/holiday restriction rule.
5. Deliver a **live Power BI dashboard** connected to the Oracle PDB for organisers.

## 3. Data source

**SeatGeek Events & Ticket Listings Dataset** by Rebrowser (2026), **CC BY-NC 4.0** (educational use allowed), with no personal data.
Links: [Hugging Face](https://huggingface.co/datasets/rebrowser/seatgeek-dataset) · [Kaggle](https://www.kaggle.com/datasets/rebrowser/seatgeek-dataset)

| Entity | Records |
|---|---|
| Events | 1,364 unique (1,397 snapshot rows) |
| Seat listings | 30,000 |
| Venues (with capacity, coordinates) | 194 |
| Performers | 265 |

Details, data-quality counts and known limitations are in [data/dataset_card.md](data/dataset_card.md).

## 4. Proposed solution

SmartTicket is an Oracle 19c+ pluggable database. **All business rules live in PL/SQL.** A sale succeeds only when the seat is free, the event is open, the buyer is under their limit and the payment matches. Each ticket can be scanned in only once. Every action, including refused ones, is written to an audit log, and Power BI reads the data live.

## 5. Planned tables (16, in 3NF)

The full design is in [docs/design/](docs/design/): see the [ERD](docs/design/erd.png) and the [data dictionary](docs/design/data_dictionary.md).

| # | Table | Purpose | Key relationships |
|---|---|---|---|
| 0 | `CATEGORIES` | Category hierarchy (sports → basketball → nba); added in Phase II | Self-referencing; 1 category → many events, performers |
| 1 | `VENUES` | Venue, city, country, capacity, latitude/longitude | 1 venue → many sections, events |
| 2 | `PRICE_TIERS` | VIP, Premium, Silver, Bronze | 1 tier → many sections |
| 3 | `SECTIONS` | Seating sections of a venue (e.g. "Section 211") | FK venue, FK tier |
| 4 | `PERFORMERS` | Teams and artists | M:N with events |
| 5 | `EVENTS` | Event name, category, start/end, status, sales window | FK venue |
| 6 | `EVENT_PERFORMERS` | Bridge table for the event ↔ performer M:N relationship | FK event, FK performer |
| 7 | `EVENT_PRICES` | Price in RWF per event and tier | FK event, FK tier |
| 8 | `TICKETS` | One row per seat per event: row, seat, status (AVAILABLE / HELD / SOLD / USED / CANCELLED) | FK event, FK section; UNIQUE (event, section, row, seat) |
| 9 | `CUSTOMERS` | Anonymous buyer code, region, registration date | 1 customer → many bookings |
| 10 | `BOOKINGS` | Booking header: customer, time, hold expiry, status (the total is computed by `fn_booking_total`) | FK customer |
| 11 | `BOOKING_ITEMS` | Tickets in a booking, with price paid | FK booking, FK ticket; a ticket is in at most one active booking (`trg_no_double_sale`) |
| 12 | `PAYMENTS` | MoMo / card / cash, amount, reference, status | FK booking |
| 13 | `GATE_SCANS` | Every scan at the gate: time, gate, result (ADMITTED / DENIED) | FK ticket |
| 14 | `PUBLIC_HOLIDAYS` | Dates used by the restriction rule | — |
| 15 | `AUDIT_LOG` | User, action, table, time, status (ALLOWED / DENIED), message | — |

## 6. Planned PL/SQL features (and where each is used)

**Procedures**
- `sp_book_tickets(p_customer, p_event, p_ticket_list)` puts the chosen seats on hold and creates a `PENDING` booking.
- `sp_record_payment(p_booking, p_method, p_amount)` confirms the booking only when the amount equals `fn_booking_total`, and marks the tickets `SOLD`.
- `sp_cancel_booking(p_booking)` releases seats back to `AVAILABLE` and marks the payment for refund.
- `sp_scan_ticket(p_ticket, p_gate)` admits a `SOLD` ticket once and sets it to `USED`.

**Functions**
- `fn_available_seats(p_event, p_tier)` returns the seats left, shown on the dashboard.
- `fn_booking_total(p_booking)` adds up the booking items' prices.
- `fn_occupancy_pct(p_event)` returns sold seats ÷ capacity.
- `fn_customer_ticket_count(p_customer, p_event)` is used by the anti-scalping trigger.

**Cursors**
- An explicit cursor in `sp_release_expired_holds` loops over `PENDING` bookings older than 15 minutes and cancels them, so unpaid holds do not block seats.
- `BULK COLLECT` with a parameterised cursor produces the per-event sales report.

**Packages**
- `pkg_ticketing`: booking, payment, cancellation and the custom exceptions
- `pkg_gate`: gate scanning and entry validation
- `pkg_reports`: analytics using window functions (`RANK` of events by revenue per venue, `LAG` for daily sales change, running totals)

**Triggers**
- `trg_no_double_sale` blocks adding a ticket to a booking unless the ticket is `AVAILABLE` or `HELD` by that booking.
- `trg_ticket_limit` (compound trigger) blocks a sale that would give one customer **more than 6 tickets for the same event**. This is the anti-scalping rule.
- `trg_event_open` blocks booking for an event that is `CANCELLED` or has already started.
- `trg_single_entry` blocks a second scan of a `USED` ticket and logs a `DENIED` attempt. This prevents shared or fake QR codes.
- `trg_restrict_dml` blocks INSERT/UPDATE/DELETE on weekdays and on dates in `PUBLIC_HOLIDAYS` (the Phase VI restriction rule).
- `trg_audit_*` (compound triggers) write every DML action to `AUDIT_LOG`. Denied actions are logged through an **autonomous transaction**, so the log entry survives the rollback.

**Exceptions** (user-defined, raised with `RAISE_APPLICATION_ERROR`)

| Code | Exception | Raised when |
|---|---|---|
| -20001 | `e_seat_unavailable` | The seat is already sold or held |
| -20002 | `e_limit_exceeded` | The customer would have more than 6 tickets for the event |
| -20003 | `e_event_closed` | The event is cancelled or has started |
| -20004 | `e_already_scanned` | The ticket has already been used at the gate |
| -20005 | `e_payment_mismatch` | The amount paid ≠ the booking total |
| -20010 | `e_restricted_day` | DML is attempted on a weekday or public holiday |

## 7. Innovation: live Power BI dashboard (Analytics dashboard option)

**Tool:** Power BI Desktop connected to the Oracle PDB in **DirectQuery** mode (built-in ODP.NET driver / Oracle Client for Microsoft Tools).

| Page | Shows |
|---|---|
| Sales overview | Revenue (RWF), tickets sold, sales by tier and category, daily trend |
| Event occupancy | Sold vs capacity per event, a venue map from latitude/longitude, events close to selling out |
| Gate & security | Admitted vs denied scans, denied scalping and double-sale attempts per day (from `AUDIT_LOG`) |

The dashboard only *reads* data. All rules are enforced by the PL/SQL procedures and triggers. It will be demonstrated live in Phase VII and documented in `innovation/`.

## 8. Repository structure

```
fumba_25401_smartTicket/
├── README.md
├── README.md             # [Phase 0] project overview, updated every phase
├── data/
│   ├── raw/              # [Phase 0 / II] dataset exactly as downloaded (never edited)
│   ├── *_all.csv         # [Phase II] daily files joined, values unchanged
│   └── dataset_card.md   # [Phase II] source, licence, size, data-quality counts
├── docs/
│   ├── research/         # [Phase 0] research_log.md
│   ├── proposal/         # [Phase 0] proposal (.docx and .pdf)
│   ├── presentation/     # [Phase 0] slides (.pptx and .pdf)
│   ├── business_process/ # [Phase I] BPMN diagram (.drawio, .pdf, .png), explanation .pdf
│   └── design/           # [Phase II] normalization.md, erd.png, data_dictionary.md
├── database/setup/       # [Phase III] 01–05 SQL scripts: PDB, user, tablespaces, archive log, verify
├── database/ddl/         # [Phase IV] tables, constraints, indexes, views
├── database/dml/         # [Phase IV] staging load, cleaning, table load
├── database/tests/       # [Phase IV] constraint tests, delete rules, validation
├── database/run_phase5.sql # [Phase V] master runner for all PL/SQL objects
├── plsql/
│   ├── packages/         # [Phase V] pkg_ticketing, pkg_gate, pkg_reports
│   ├── procedures/       # [Phase V] sp_book_tickets, sp_record_payment, sp_cancel_booking, sp_scan_ticket, sp_release_expired_holds
│   ├── functions/        # [Phase V] fn_booking_total, fn_available_seats, fn_occupancy_pct, fn_customer_ticket_count
│   └── analytics/        # [Phase V] five window-function analytics queries
├── tests/                # [Phase V] end-to-end PL/SQL test script
├── queries/              # [Phase IV] joins, GROUP BY, subqueries, views, execution plan
├── screenshots/          # [Phase III–IV] evidence screenshots and verify output
└── (later phases add: innovation/ [VII])
```

## 9. References

- Courty, P. (2003). Some economics of ticket resale. *Journal of Economic Perspectives, 17*(2), 85–97. https://doi.org/10.1257/089533003765888449
- Iyamuremye, J. (2025, November 14). The wait is over! Tickets for Davido's Kigali concert, sponsored by Skol Malt, are now on sale. *InyaRwanda*. https://inyarwanda.com/en/news/the-wait-is-over-tickets-for-davidos-kigali-concert-sponsored-by-skol-malt-are-now-on-sale-1763145382294
- Kagina, A. (2024, April 18). Rwanda's events industry rakes in $95m in 2023. *The New Times*. https://www.newtimes.co.rw/article/16078/news/economy/rwandas-events-industry-rakes-in-95m-in-2023
- Leslie, P., & Sorensen, A. (2014). Resale and rent-seeking: An application to ticket markets. *The Review of Economic Studies, 81*(1), 266–300.
- Microsoft. (2026). *Power Query Oracle database connector*. Microsoft Learn. https://learn.microsoft.com/en-us/power-query/connectors/oracle-database
- Oracle. (2026). *Oracle Database PL/SQL language reference, 19c* (E96448-09). https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/
- Rafati Niya, S., Bachmann, S., Brasser, C., Bucher, M., Spielmann, N., & Stiller, B. (2022). DeTi: A decentralized ticketing management platform. *Journal of Network and Systems Management, 30*, Article 52. https://doi.org/10.1007/s10922-022-09675-3
- Rebrowser. (2026). *SeatGeek events & ticket listings dataset* [Data set]. Hugging Face. https://huggingface.co/datasets/rebrowser/seatgeek-dataset
