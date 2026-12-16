



-- Dados de teste do ambiente local (docker compose). NÃO são aplicados no cluster.
-- Placeholder: __TEST_DATA_PASSWORD_HASH__ = SHA-512 de (senha de teste + pepper), em hexadecimal minúsculo.
-- IDs fixos para que os testes sejam previsíveis.
INSERT INTO employees ("Id", "CreatedAt", "UpdatedAt", "Status", "Name", "Email", "PasswordHash", "Role") VALUES
    ('a0000000-0000-0000-0000-000000000001', now(), NULL, 1, 'Mecânico Teste', 'mecanico@autogarage.local', '__TEST_DATA_PASSWORD_HASH__', 1),
    ('a0000000-0000-0000-0000-000000000002', now(), NULL, 1, 'Atendente Teste', 'atendente@autogarage.local', '__TEST_DATA_PASSWORD_HASH__', 2),
    ('a0000000-0000-0000-0000-000000000003', now(), now(), 0, 'Atendente Inativo', 'atendente.inativo@autogarage.local', '__TEST_DATA_PASSWORD_HASH__', 2);

INSERT INTO services ("Id", "CreatedAt", "UpdatedAt", "Status", "Name", "Description", "Price") VALUES
    ('b0000000-0000-0000-0000-000000000001', now(), NULL, 1, 'Troca de óleo', 'Troca de óleo e filtro', 150.00),
    ('b0000000-0000-0000-0000-000000000002', now(), now(), 0, 'Alinhamento', 'Alinhamento de direção', 80.00);

-- Filtro com estoque cheio: a entrada de 10 unidades atualiza UpdatedAt, como IncreaseStock.
INSERT INTO materials ("Id", "CreatedAt", "UpdatedAt", "Status", "Name", "Description", "Price", "StockQuantity", "StockMinimum") VALUES
    ('c0000000-0000-0000-0000-000000000001', now(), now(), 1, 'Filtro de óleo', 'Filtro de óleo do motor', 35.90, 10, 3),
    ('c0000000-0000-0000-0000-000000000002', now(), NULL, 1, 'Pastilha de freio', 'Jogo de pastilhas dianteiras', 120.00, 0, 2);

-- CPFs gravados só com dígitos, como o Value Object Document.
INSERT INTO customers ("Id", "CreatedAt", "UpdatedAt", "Status", "Name", "Document", "DocumentType", "Email", "Ddd", "PhoneNumber") VALUES
    ('d0000000-0000-0000-0000-000000000001', now(), NULL, 1, 'Cliente Um', '52998224725', 1, 'cliente1@autogarage.local', '41', '999990001'),
    ('d0000000-0000-0000-0000-000000000002', now(), NULL, 1, 'Cliente Dois', '39053344705', 1, 'cliente2@autogarage.local', '41', '999990002'),
    ('d0000000-0000-0000-0000-000000000003', now(), NULL, 1, 'Cliente Três', '11144477735', 1, 'cliente3@autogarage.local', '41', '999990003');

-- Placas normalizadas, como o Value Object Plate (PlateType 2 = MERCOSUL).
INSERT INTO vehicles ("Id", "CreatedAt", "UpdatedAt", "Status", "Brand", "Model", "Plate", "PlateType", "Year", "VehicleType", "CustomerId") VALUES
    ('e0000000-0000-0000-0000-000000000001', now(), NULL, 1, 'Ford', 'Ka', 'ABC1D23', 2, 2016, 1, 'd0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000002', now(), NULL, 1, 'Fiat', 'Uno', 'DEF2G34', 2, 2018, 1, 'd0000000-0000-0000-0000-000000000002'),
    ('e0000000-0000-0000-0000-000000000003', now(), NULL, 1, 'VW', 'Gol', 'GHI3J45', 2, 2020, 1, 'd0000000-0000-0000-0000-000000000003');

-- Uma OS recebida por cliente/veículo, com o histórico inicial de status (RECEIVED = 1).
INSERT INTO service_orders ("Id", "CustomerId", "VehicleId", "Status", "BudgetTotal", "BudgetSentAt", "Observation", "CancellationReason", "CreatedAt", "UpdatedAt") VALUES
    ('f0000000-0000-0000-0000-000000000001', 'd0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001', 1, NULL, NULL, NULL, NULL, now(), NULL),
    ('f0000000-0000-0000-0000-000000000002', 'd0000000-0000-0000-0000-000000000002', 'e0000000-0000-0000-0000-000000000002', 1, NULL, NULL, NULL, NULL, now(), NULL),
    ('f0000000-0000-0000-0000-000000000003', 'd0000000-0000-0000-0000-000000000003', 'e0000000-0000-0000-0000-000000000003', 1, NULL, NULL, NULL, NULL, now(), NULL);

-- EventType 1 = STATUS_CHANGE. Criação da OS: FromStatus nulo, ToStatus RECEIVED, feito pelo mecânico.
INSERT INTO service_order_status_history ("Id", "ServiceOrderId", "EventType", "FromStatus", "ToStatus", "ItemId", "ItemDirection", "EmployeeId", "CreatedAt", "IsCustomerAction") VALUES
    (gen_random_uuid(), 'f0000000-0000-0000-0000-000000000001', 1, NULL, 1, NULL, NULL, 'a0000000-0000-0000-0000-000000000001', now(), false),
    (gen_random_uuid(), 'f0000000-0000-0000-0000-000000000002', 1, NULL, 1, NULL, NULL, 'a0000000-0000-0000-0000-000000000001', now(), false),
    (gen_random_uuid(), 'f0000000-0000-0000-0000-000000000003', 1, NULL, 1, NULL, NULL, 'a0000000-0000-0000-0000-000000000001', now(), false);
