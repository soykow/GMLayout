//	Soykow (c) 2026
//
//	Permission is hereby granted, free of charge, to any person obtaining a copy
//	of this software and associated documentation files (the "Software"), to deal
//	in the Software without restriction, including without limitation the rights
//	to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//	copies of the Software, and to permit persons to whom the Software is
//	furnished to do so, subject to the following conditions:
//
//	The above copyright notice and this permission notice shall be included in all
//	copies or substantial portions of the Software
//
//	THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//	IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//	FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//	AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//	LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//	OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//	SOFTWARE

///	@function
///	@description Загрузка расширения
///	@ignore
#define __gmlayout_init
	global.__gmlayout_root_node = undefined;						//	Основной узел всего лейаута интерфейса
	global.__gmlayout_root_node_child_node_references_map = { };	//	Структура плоских ссылок на все вложенные дочерние узлы основного
	global.__gmlayout_child_node_templates = { };					//	Структура шаблонов узлов, которые нужно вставить
	global.__gmlayout_struct =										//	Структура позиции лейаута текущего узла
	{
		width:		0,		//	Размеры узла; Ширина
		height:		0,		//	Высота
		
		left:		0,		//	Позиция левого-верхнего угла; По горизонтали
		top:		0,		//	По вертикали
		
		right:		0,		//	Позиция правого-нижнего угла; По горизонтали
		bottom:		0,		//	По вертикали
		
		xcenter:	0,		//	Центральная точка; Ширина
		ycenter:	0,		//	Высота
	};

	var _nodes_scheme_struct = GMLayoutRoot( );							//	Структура узлов / групп всего интерфейса
	var _nodes_number = struct_names_count( _nodes_scheme_struct );		//	Количество описанных узлов
	
	//	В структуре описан хотя бы один узел
	//	Подготовка структуры конечного узла
	if ( _nodes_number > 0 )
	{
		var _root_node_struct = { nodes: [ ] };		//	Структура конечного узла интерфейса

		var _nodes_names = struct_get_names( _nodes_scheme_struct );	//	Список имен узлов
		
		var _node_name_index = 0;	//	Индекс имени узла
		
		var _node_name = "";		//	Имя узла
		var _node = undefined;		//	Указатель на структуру узла
		
		repeat ( _nodes_number )
		{
				_node_name = _nodes_names[ _node_name_index ++ ];
				_node = struct_get( _nodes_scheme_struct, _node_name );
				
				_node.name =	_node_name;
				
				_node.width =			"100%";
				_node.height =			"100%";
				_node.positionType =	"absolute";
				
			array_push( _root_node_struct.nodes, _node );
		};
		
		global.__gmlayout_root_node = flexpanel_create_node( _root_node_struct );
									  room_instance_add( room_first, 0, 0, GMLayoutResizeHandler );
	};
	
	__gmlayout_prepare_references_map( global.__gmlayout_root_node, global.__gmlayout_root_node, "" );
	__gmlayout_update( );

///	@function
///	@description Подготовка ссылок на дочерние узлы основного
///	@parameter {Pointer.FlexpanelNode} _node Указатель на текущий узел
///	@parameter {Pointer.FlexpanelNode} _parent_node Указатель на узел-родитель текущего
///	@parameter {String} _fullname Полное имя с сохранением контекста
///	@ignore
#define __gmlayout_prepare_references_map
	var _node = argument0;			//	Текущий узел
	var _parent_node = argument1;	//	Родительский узел текущего
	var _fullname = argument2;		//	Полное плоское имя до узла

	var _node_name = flexpanel_node_get_name( _node );		//	Имя узла
					
	//	Имя узла описано
	//	Сохранение ссылки на узел
	if ( not is_undefined( _node_name ) )
	{
		var _is_root = _fullname == "";		//	Узел описан в верхнем уровне
		var _path_to = _fullname;			//	Сохранение строки пути до узла
		
			_fullname = ( _fullname == "" ) ? _node_name
											: _fullname + "." + _node_name;
																	
		struct_set( global.__gmlayout_root_node_child_node_references_map, _fullname, 
		{
			parent_node:	_parent_node,		//	Родительский узел, в котором лежит текущий
			root:			_is_root,			//	Является ли узел высокоуровневым
			path_to:		_path_to,			//	Путь до узла ( игнорируя его имя )
			node:			_node				//	Ссылка на текущий узел
		} );
	};
			
	var _child_node_index = 0;		//	Индекс дочернего узла текущего
	repeat ( flexpanel_node_get_num_children( _node ) ) __gmlayout_prepare_references_map( flexpanel_node_get_child( _node, _child_node_index ++ ), _node, _fullname );

///	@function
///	@description Обновление корневого узла
///	@ignore
#define __gmlayout_update
	flexpanel_calculate_layout( global.__gmlayout_root_node, display_get_gui_width( ), display_get_gui_height( ) );

///	@function
///	@description Создаёт указанное количество дочерних узлов внутри родительского узла ( по его полному имени ). Возвращает 'true', если количество дочерних узлов изменилось, и 'false', если осталось прежним
///	@parameter {String} _template_fullname Полное имя узла-шаблона
///	@parameter {Real} _number Количество дочерних узлов
///	@return {Bool}
#define gmlayout_update_nodes_number
	var _template_fullname = argument0;		//	Полное имя узла-шаблона
	var _number = argument1;				//	Количество дочерних узлов

	var _template = struct_get( global.__gmlayout_child_node_templates, _template_fullname );	//	Данные шаблона
	var _first_update = is_undefined( _template );												//	Является ли это первый вызов функции с этим шаблоном
	
	//	Структура шаблона не была сохранена в кэше
	//	Подготовка и кэширование структуры шаблона
	if ( _first_update )
	{
		var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _template_fullname );	//	Данные узла

		//	Данные узла невалидны или узел является высокоуровневым
		//	Ранний выход из функции
		if ( is_undefined( _node ) or _node.root ) exit;
		
			_template =
			{
				struct:			flexpanel_node_get_struct( _node.node ),	//	Структура шаблона
				path_to:		_node.path_to,								//	Путь к узлу
				parent_node:	_node.parent_node							//	Указатель на родительский узел
			};
		
		struct_set( global.__gmlayout_child_node_templates, _template_fullname, _template );
		
		var _nodes_fullnames = struct_get_names( global.__gmlayout_root_node_child_node_references_map );
		
		var _node_fullname_index = 0;	//	Индекс полного имени узла в списке
		var _node_fullname = "";		//	Полное имя узла
		
		repeat ( array_length( _nodes_fullnames ) )
		{
				_node_fullname = _nodes_fullnames[ _node_fullname_index ++ ];
				
			//	Имя узла начинается также, как имя шаблона
			//	Удаление узла из памяти
			if ( string_starts_with( _node_fullname, _template_fullname ) )
			{
				flexpanel_delete_node( struct_get( global.__gmlayout_root_node_child_node_references_map, _node_fullname ).node, false );
				struct_remove( global.__gmlayout_root_node_child_node_references_map, _node_fullname );
			};
		};
	};
	
	//	Количество узлов внутри родительского не совпадает с указанным количеством
	//	Добавление узлов
	if ( flexpanel_node_get_num_children( _template.parent_node ) != _number or _first_update )
	{
		flexpanel_node_remove_all_children( _template.parent_node );
			
		var _child_node_index = -1;		//	Индекс дочернего узла в списке
		var _child_node = undefined;	//	Указатель на дочерний узел
			
		repeat ( _number ) 
		{
				_child_node_index ++;
				_child_node = flexpanel_create_node( _template.struct );

			flexpanel_node_set_name( _child_node, _template.struct.name + string( _child_node_index ) );
			flexpanel_node_insert_child( _template.parent_node, _child_node, _child_node_index );
				
			__gmlayout_prepare_references_map( _child_node, _template.parent_node, _template.path_to );
		};
		
		__gmlayout_update( );
	};

///	@function
///	@description Возвращает данные позиции и размеров узла по его полному имени: left, top, right, bottom, width, height, xcenter, ycenter. Полученные данные записываются в зарезервированную глобальную переменную 'gmlayout_struct', что позволяет обращаться к ним позже. Если узел не найден - возвращает 'undefined'
///	@parameter {String} _fullname Полное имя узла
///	@return {Struct OR Undefined}
#define gmlayout_target
	var _fullname = argument0;																		//	Полное имя узла
	var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _fullname );		//	Данные узла
		
	//	Узел валидный
	//	Получение данных позиции узла
	if ( not is_undefined( _node ) )
	{
		var _layout = flexpanel_node_layout_get_position( _node.node, false );		//	Сырые данные лейаута узла
		
		var _right  = _layout.left + _layout.width;		//	Правый-нижний угол узла; По горизонтали
		var _bottom = _layout.top  + _layout.height;	//	По вертикали
		
		global.__gmlayout_struct.width  =		_layout.width;
		global.__gmlayout_struct.height =		_layout.height;
		
		global.__gmlayout_struct.left =			_layout.left;
		global.__gmlayout_struct.top  =			_layout.top;
		
		global.__gmlayout_struct.right =		_right;
		global.__gmlayout_struct.bottom =		_bottom;
		
		global.__gmlayout_struct.xcenter =		( _layout.left + _right  ) * 0.5;
		global.__gmlayout_struct.ycenter =		( _layout.top  + _bottom ) * 0.5;
		
		return variable_clone( global.__gmlayout_struct );
	};
	
	return undefined;

///	@function
///	@description Возвращает прямую ссылку на узел по его имени. Если узел не найден - возвращает 'undefined'
///	@parameter {String} _fullname Полное плоское имя узла
///	@return {Pointer.FlexpanelNode OR Undefined}
#define gmlayout_get_node
	var _fullname = argument0;																		//	Полное плоское имя узла
	var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _fullname );		//	Данные узла
		
	return is_undefined( _node ) ? undefined
								 : _node.node;

///	@function
///	@description Изменяет ширину конкретного узла
///	@parameter {String} _fullname Полное плоское имя узла
///	@parameter {Real} _width Ширина
#define gmlayout_set_width
	var _fullname = argument0;		//	Полное плоское имя узла
	var _width = argument1;			//	Ширина

	var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _fullname );		//	Данные узла
		
	//	Узел существует
	//	Изменение ширины узла флекспанели
	if ( not is_undefined( _node ) ) 
	{
		flexpanel_node_style_set_width( _node.node, _width, flexpanel_unit.point );
		__gmlayout_update( );
	};

///	@function
///	@description Изменяет высоту конкретного узла
///	@parameter {String} _fullname Полное плоское имя узла
///	@parameter {Real} _height Высота
#define gmlayout_set_height
	var _fullname = argument0;		//	Полное плоское имя узла
	var _height = argument1;		//	Высота

	var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _fullname );		//	Данные узла
		
	//	Узел существует
	//	Изменение высоты узла флекспанели
	if ( not is_undefined( _node ) ) 
	{
		flexpanel_node_style_set_height( _node.node, _height, flexpanel_unit.point );
		__gmlayout_update( );
	};

///	@function
///	@description Изменяет горизонтальную позицию конкретного узла
///	@parameter {String} _fullname Полное плоское имя узла
///	@parameter {Real} _x Позиция по горизонтали
#define gmlayout_set_x
	var _fullname = argument0;		//	Полное плоское имя узла
	var _x = argument1;				//	Позиция по горизонтали

	var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _fullname );		//	Данные узла
		
	//	Узел существует
	//	Изменение горизонтальной позиции узла флекспанели
	if ( not is_undefined( _node ) ) 
	{
		flexpanel_node_style_set_position( _node.node, flexpanel_edge.left, _x, flexpanel_unit.point );
		__gmlayout_update( );
	};

///	@function
///	@description Изменяет вертикальную позицию конкретного узла
///	@parameter {String} _fullname Полное плоское имя узла
///	@parameter {Real} _y Позиция по вертикали
#define gmlayout_set_y
	var _fullname = argument0;		//	Полное плоское имя узла
	var _y = argument1;				//	Позиция по вертикали

	var _node = struct_get( global.__gmlayout_root_node_child_node_references_map, _fullname );		//	Данные узла
		
	//	Узел существует
	//	Изменение вертикальной позиции узла флекспанели
	if ( not is_undefined( _node ) ) 
	{
		flexpanel_node_style_set_position( _node.node, flexpanel_edge.top, _y, flexpanel_unit.point );
		__gmlayout_update( );
	};

///	@function
///	@description Проверка нахождения точки в рамках указанной структуры лейаута ( или 'gmlayout_struct', если не указана )
///	@parameter {Real} _x Точка; По горизонтали
///	@parameter {Real} _y По вертикали
///	@parameter {Struct} _layout_struct Структура лейаута
///	@return {Bool}
#define gmlayout_point_in
	var _x = argument0;												//	Точка; По горизонтали
	var _y = argument1;												//	По вертикали
	var _layout_struct = argument[2] ?? global.__gmlayout_struct;	//	Структура лейаута

	return point_in_rectangle( _x, _y, _layout_struct.left, _layout_struct.top, _layout_struct.right - 1, _layout_struct.bottom - 1 );