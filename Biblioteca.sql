use Biblioteca;

create table Usuario(
	Id int identity (1,1) not null,
	Nome varchar(50) not null,
	CPF char(11) not null,
	Email varchar(50) not null,
	Data_cadastro date not null,

	constraint pk_Usuario primary key (Id),
	constraint un_Usuario unique (CPF)
);

create table Usuario_Fone(
	Fone varchar(14) not null,
	Tipo varchar(15) not null,	
	Id_usuario int not null,

	constraint pk_fone primary key (Id_Usuario,fone),
	constraint fk_Usuario_Fone foreign key (Id_Usuario) references Usuario(Id)
	
);

create table Autor(
	Codigo_autor int identity(1,1) not null,
	Nome varchar(50) not null,
	CPF char(11) not null,
	Nacionalidade varchar(30) null,

	constraint pk_Autor primary key (codigo_autor),
	constraint un_Autor unique (CPF)
	
);

create table Livro(
	ISBN varchar(20) not null,
	Titulo varchar(50) not null,
	Editora varchar(50) null,
	Ano_Publicacao int null,
	Quantidade int not null,

	constraint pk_ISBN primary key (ISBN)	
);

create table Autor_Livro(
	Id int identity(1,1) not null,
	Codigo_autor int not null,
	ISBN varchar(20) not null,

	constraint pk_Autor_Livro primary key (id),
	constraint fk_Autor_Livro_Autor foreign key (codigo_autor) references Autor(codigo_autor),
	constraint fk_Autor_Livro_Livro foreign key (ISBN) references Livro(ISBN),
	constraint un_Autor_Livro unique(Codigo_autor, ISBN)
);

create table Emprestimo(
	Id int identity (1,1) not null,
	ISBN varchar(20) not null,
	Id_Usuario int not null,
	Dt_Emprestimo date not null,
    Dt_Prev_Devolucao date not null,
    Dt_Real_Devolucao date null,
    Situacao varchar(20) not null default 'Ativo',

	constraint pk_Emprestimo primary key (id),
	constraint fk_Emprestimo_Livro foreign key (ISBN) references Livro(ISBN),
	constraint fk_Emprestimo_Usuario foreign key (Id_Usuario) references Usuario(id) 

);

GO

create or alter procedure SP_CadastrarUsuario
	@Nome varchar(50),
	@CPF char(11),
	@Email varchar(50)	
as
begin
	insert into Usuario(Nome, CPF, Email, Data_Cadastro)
	values (@Nome, @CPF, @Email, GETDATE())
end;
GO

create or alter procedure SP_UsuarioFone
	@Fone varchar(14),
	@Tipo varchar(15),
	@Id_usuario int
as
begin
	insert into Usuario_Fone(Fone, Tipo, Id_usuario)
	values (@Fone, @Tipo, @Id_usuario)
end;
GO

create or alter procedure SP_CadastrarAutor
	@Nome varchar(50),
	@CPF char(11),
	@Nacionalidade varchar(30) = null
as
begin
	insert into Autor(Nome,CPF,Nacionalidade)
	values(@Nome, @CPF, @Nacionalidade)
end;
GO

create or alter procedure SP_CadastrarLivro
	@ISBN varchar(20),
	@Titulo varchar(50),
	@Editora varchar(50) = null,
	@Ano_Publicacao int = null,
	@Quantidade int
as
begin
	insert into Livro(ISBN, Titulo, Editora, Ano_Publicacao, Quantidade)
	values (@ISBN, @Titulo, @Editora, @Ano_Publicacao, @Quantidade)
end;
GO

create or alter procedure SP_AutorLivro
	@Codigo_autor int,
	@ISBN varchar(20)
as
begin
	insert into Autor_Livro(Codigo_autor, ISBN)
	values (@Codigo_autor, @ISBN)
end;
GO

create or alter procedure SP_EmprestarLivro
	@ISBN varchar(20),
	@Id_Usuario int
as
begin
	if exists(select Id_Usuario from Emprestimo where Id_Usuario = @Id_Usuario and Situacao = 'Atrasado')
	begin
		print 'O usuario esta com devolucao atrasada'
		return;
	end;
	if exists(select ISBN from Livro where ISBN = @ISBN and Quantidade <=0)
	begin
		print 'Nao tem o livro em estoque'
		return;
	end;
	insert into Emprestimo(ISBN, Id_Usuario, Dt_Emprestimo, Dt_Prev_Devolucao)
	values(@ISBN, @Id_Usuario, GETDATE(),DATEADD(DAY, 7, GETDATE()))

	update Livro
		set Quantidade = Quantidade -1
		where ISBN = @ISBN  
end;
GO

create or alter procedure SP_DevolverLivro
	@ISBN varchar(20),
	@Id_Usuario int
as
begin
	if not exists(select Id_Usuario from Emprestimo where ISBN = @ISBN and Id_Usuario = @Id_Usuario and Situacao <> 'Devolvido')
	begin 
		print 'Nao tem livro nesse cadastro'
		return;
	end;

	update Emprestimo
		set Dt_Real_Devolucao = GETDATE(), Situacao = 'Devolvido'
		where ISBN = @ISBN and Id_Usuario = @Id_Usuario and Situacao <> 'Devolvido'

	update Livro	
		set Quantidade = Quantidade +1
		where ISBN = @ISBN 	

end;
GO

select * from Usuario;
select * from Usuario_fone;
select * from Autor;
select * from Livro;
select * from Autor_Livro;
select * from Emprestimo;


exec SP_CadastrarUsuario 'Rogerio', '11122211122','rogerio@uol.com.br';
exec SP_CadastrarUsuario 'Joana', '11133311133','joana@gmail.com.br';
exec SP_CadastrarUsuario 'Pedro', '55522255522','pedro@outlook.com.br';
exec SP_CadastrarUsuario 'Miguel', '11177711177','migul@ig.com.br';


exec SP_UsuarioFone '99958-3625' , 'Celular', 1;
exec SP_UsuarioFone '3331-2050' , 'Residencial', 2;
exec SP_UsuarioFone '3336-9074' , 'Comercial', 3;
exec SP_UsuarioFone '99970-8792' , 'Celular', 4;
exec SP_UsuarioFone '3331-4490' , 'Residencial', 1;


exec SP_CadastrarAutor 'jorge amado', '98765432100', 'Brasileiro';
exec SP_CadastrarAutor 'Josw Saramago', '12345678911', 'Portugues';
exec SP_CadastrarAutor 'Machado de assis', '45678912344', 'Brasileiro';
exec SP_CadastrarAutor 'Clarice Lispector', '36925814733', null;


exec SP_CadastrarLivro '0011', 'Capitaes de Areia' , 'Livraria Olimpio' , 1937 , 5;
exec SP_CadastrarLivro '0012', 'Sobre a Cegueira' , 'Companhia das Letras' , null , 2;
exec SP_CadastrarLivro '0014', 'Dom Casmurro' , 'Livraria Garnier' , 1899 , 1;
exec SP_CadastrarLivro '0015', 'Capitaes de Areia' , null , 1977 , 3;


exec SP_AutorLivro 1, '0011';
exec SP_AutorLivro 2, '0012';
exec SP_AutorLivro 3, '0014';
exec SP_AutorLivro 4, '0015';
exec SP_AutorLivro 1, '0014';

exec SP_EmprestarLivro '0014' , 1;

exec SP_DevolverLivro '0014', 1;
