package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.text.TextFormatAlign;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class PrenticeOrTeacherListPanel extends Sprite
   {
      
      private var _level:MLabel;
      
      private var _indexEnd:int;
      
      private var _selectCharId:int;
      
      private var _indexBegin:int;
      
      private var _line:Sprite;
      
      private var _name:MLabel;
      
      private var _clearTimeout:int = -1;
      
      private var _list:List;
      
      private var _job:MLabel;
      
      public function PrenticeOrTeacherListPanel()
      {
         super();
         this.init();
         this.dolayout();
      }
      
      private function newMLabel(param1:String, param2:uint = 16777215) : MLabel
      {
         var _loc3_:MLabel = BaseUtil.getLabel(param1,param2);
         _loc3_.adjustContent = false;
         _loc3_.align = TextFormatAlign.CENTER;
         addChild(_loc3_);
         return _loc3_;
      }
      
      public function updateView(param1:Array) : void
      {
         var _loc2_:DataProvider = null;
         if(param1.length > 0)
         {
            _loc2_ = new DataProvider(param1);
            this._list.dataProvider = _loc2_;
            this._list.selectedIndex = 0;
            this._list.verticalScrollPosition = 0;
            this._selectCharId = this._list.getItemAt(this._list.selectedIndex).charId;
            if(this._clearTimeout != -1)
            {
               clearTimeout(this._clearTimeout);
               this._clearTimeout = -1;
            }
            this._clearTimeout = setTimeout(this.requestCharInfo,1000);
         }
      }
      
      private function init() : void
      {
         this._name = this.newMLabel(LangUtil.get("RANK_LIST_NAME"));
         this._level = this.newMLabel(LangUtil.get("CHARACTOR_LEVEL"));
         this._job = this.newMLabel(LangUtil.get("CHARACTOR_JOB"));
         this._line = new LineHPicF();
         this._line.width = 308;
         this._line.height = 2;
         addChild(this._line);
         this._list = new List();
         this._list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._list.verticalScrollPolicy = ScrollPolicy.ON;
         this._list.verticalScrollPosition = 0;
         this._list.width = 308;
         this._list.height = 216;
         this._list.setStyle("cellRenderer",PrenticeOrTeacherListRenderer);
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.onClickList,false,0,true);
         addChild(this._list);
      }
      
      private function requestCharInfo() : void
      {
         API.client.Tutor_requestCharInfo(this._selectCharId);
      }
      
      private function onClickList(param1:ListEvent) : void
      {
         if(this._selectCharId != param1.item.charId)
         {
            this._selectCharId = param1.item.charId;
            API.client.Tutor_requestCharInfo(this._selectCharId);
         }
      }
      
      public function get selectCharId() : int
      {
         return this._selectCharId;
      }
      
      private function dolayout() : void
      {
         this._name.x = 0;
         this._name.y = 2;
         this._name.width = 144;
         this._name.height = 20;
         this._level.x = this._name.x + this._name.width;
         this._level.y = this._name.y;
         this._level.width = 71;
         this._level.height = this._name.height;
         this._job.x = this._level.x + this._level.width;
         this._job.y = this._name.y;
         this._job.width = 71;
         this._job.height = this._name.height;
         this._line.x = 0;
         this._line.y = this._name.y + this._name.height + 2;
         this._list.x = 0;
         this._list.y = this._line.y + this._line.height + 2;
      }
   }
}

