package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import fl.controls.ComboBox;
   import fl.controls.listClasses.ICellRenderer;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.setTimeout;
   
   public class MComboBox extends ComboBox
   {
      
      private var _inputTextFormat:TextFormat;
      
      public function MComboBox()
      {
         super();
         this._inputTextFormat = new TextFormat(LangUtil.get("COMMON_FONT"),12,16777215,false,false,false,"","",TextFormatAlign.LEFT);
         addEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler);
      }
      
      override public function close() : void
      {
         highlightCell();
         highlightedCell = -1;
         if(!isOpen)
         {
            return;
         }
         dispatchEvent(new Event(Event.CLOSE));
         isOpen = false;
         API.stage.removeEventListener(MouseEvent.MOUSE_DOWN,onStageClick);
         if(list.parent)
         {
            list.parent.removeChild(list);
         }
      }
      
      private function addToStageHandler(param1:Event) : void
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler);
         dropdown.setStyle("cellRenderer",ComboBoxCellRenderer);
         setTimeout(this.setListSkin,200);
         this.setListSkin();
      }
      
      override protected function drawTextFormat() : void
      {
         inputField.textField.defaultTextFormat = this._inputTextFormat;
         inputField.textField.setTextFormat(this._inputTextFormat);
         setEmbedFonts();
      }
      
      override public function set text(param1:String) : void
      {
         var value:String = param1;
         setTimeout(function():void
         {
            inputField.text = value;
         },100);
      }
      
      override protected function onListItemUp(param1:MouseEvent) : void
      {
         API.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onListItemUp);
         if(!(param1.target is ICellRenderer) || !list.contains(param1.target as DisplayObject))
         {
            return;
         }
         editableValue = null;
         var _loc2_:int = selectedIndex;
         selectedIndex = param1.target.listData.index;
         if(_loc2_ != selectedIndex)
         {
            dispatchEvent(new Event(Event.CHANGE));
         }
         this.close();
      }
      
      public function set inputTextFormat(param1:TextFormat) : void
      {
         if(param1)
         {
            this._inputTextFormat = param1;
            inputField.setStyle("textFormat",this._inputTextFormat);
         }
      }
      
      private function setListSkin() : void
      {
         inputField.setStyle("textFormat",this._inputTextFormat);
         dropdown.setStyle("skin",ComboBox_listSkin);
         drawNow();
      }
   }
}

