#pragma once
#include "route.hpp"
#include <XPLMUtilities.h>
#include <atomic>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <iomanip>
#include <queue>
#include <thread>
#include <unordered_map>
#include <set>

// File parsing runs off the flight loop. The worker never calls XPLM or
// touches the aircraft. The main thread publishes one complete chunk per ack.
namespace ng::fmc {
using std::string;
using std::vector;
using route::Point;
inline bool ident(const string& s, size_t max=6) {
    return !s.empty() && s.size()<=max && s.find_first_not_of("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")==string::npos;
}
inline vector<string> split(const string& s,char sep) {
    vector<string> out;
    size_t i=0;
    do {
        auto j=s.find(sep,i);
        string x=s.substr(i,j-i);
        x.erase(0,x.find_first_not_of(" \t\r"));
        x.erase(x.find_last_not_of(" \t\r")+1);
        out.push_back(x);
        if(j==string::npos) break;
        i=j+1;
    } while(i<=s.size());
    return out;
}
inline double coord(const string& s) {
    if(s.size()!=9 && s.size()!=10) return 999;
    if(s.find_first_not_of("0123456789",1)!=string::npos || string("NSEW").find(s[0])==string::npos) return 999;
    int x=std::atoi(s.c_str()+1);
    return (s[0]=='S'||s[0]=='W'?-1.:1.)*(x/1000000+x/10000%100/60.+x%10000/360000.);
}
inline int altitude(const string& s) {
    return s.substr(0,2)=="FL"?std::atoi(s.c_str()+2)*100:std::atoi(s.c_str());
}
struct Fix {Point pos;string airport;int kind;};
struct Database {
    string root;
    std::unordered_multimap<string,Fix> fixes;
    std::unordered_map<string,int> loc;
    bool indexed=false;
    std::ifstream open(const string& path) const {
        std::ifstream f(root+"Custom Data/"+path);
        if(f) return f;
        return std::ifstream(root+"Resources/default data/"+path);
    }
    void index() {
        if(indexed) return;
        indexed=true;
        string s;
        for(int kind:{11,3}) {
            auto f=open(kind==11?"earth_fix.dat":"earth_nav.dat");
            while(std::getline(f,s)) {
                char id[16],area[16],region[8];
                double lat,lon;int type=11;
                if(kind==11) {
                    if(std::sscanf(s.c_str(),"%lf %lf %15s %15s %7s",&lat,&lon,id,area,region)!=5)continue;
                } else {
                    if(std::sscanf(s.c_str(),"%d %lf %lf %*s %*s %*s %*s %15s %15s %7s",&type,&lat,&lon,id,area,region)!=6) continue;
                    if(type==4 || type==5) {
                        int hz=0;
                        if(std::sscanf(s.c_str(),"%*d %*s %*s %*s %d",&hz)==1)
                            loc[string(area)+":"+id]=hz;
                        continue;
                    }
                    if(type!=2 && type!=3 && type!=12 && type!=13)continue;
                    if(type>=12)type=3;
                }
                if(ident(id) && route::valid({lat,lon}))
                    fixes.emplace(string(id)+":"+region,Fix{{lat,lon},area,type});
            }
        }
    }
    Point find(const string& key,const string& airport,int kind,Point reference) const {
        auto range=fixes.equal_range(key);
        double best=1e9;
        Point answer{999,999};
        for(auto it=range.first;it!=range.second;++it) {
            const auto& f=it->second;
            if(kind && f.kind!=kind) continue;
            if(f.airport!="ENRT" && f.airport!=airport)continue;
            double score=route::angular(reference,f.pos)+(f.airport==airport?0.:10.);
            if(score<best){best=score;answer=f.pos;}
        }
        return answer;
    }
    string procedures(const string& apt) {
        if(apt.size()!=4 || !ident(apt))return "!INVALID ENTRY";
        auto file=open("CIFP/"+apt+".dat");
        if(!file)return "!NOT IN DATABASE";
        index();
        string s;std::ostringstream out;
        out<<std::fixed<<std::setprecision(7);
        vector<vector<string>> legs;
        std::unordered_map<string,Point> rwy;
        Point center{0,0};
        while(std::getline(file,s)){
            auto v=split(s,',');
            if(v[0].substr(0,4)=="RWY:"){
                auto j=s.find(';');
                if(j==string::npos)continue;
                auto xy=split(s.substr(j+1),',');
                if(xy.size()<2)continue;
                string id=v[0].substr(4);
                Point p{coord(xy[0]),coord(xy[1])};
                if(!ident(id) || !route::valid(p))continue;
                rwy[id]=center=p;
                out<<"R "<<id<<' '<<p.lat<<' '<<p.lon<<'\n';
            } else if(v.size()>=28 && (v[0].find("SID:")==0 || v[0].find("STAR:")==0 || v[0].find("APPCH:")==0)) {
                if(v[2].empty() || v[2].size()>8 || v[3].size()>8 || v[4].size()>6)continue;
                legs.emplace_back(std::move(v));
            }
        }
        if(rwy.empty())return "!NO RUNWAY DATA";
        for(auto& v:legs){
            string group=v[0].substr(0,v[0].find(':'));
            // The third description character marks the missed approach.
            bool missed=v[8].size()>2 && v[8][2]=='M';
            if(group=="APPCH" && v[8]=="M")missed=true;
            auto localizer=loc.find(apt+":"+v[13]);
            int course=std::atoi(v[20].c_str());
            const bool trueCourse=!v[20].empty() && v[20].back()=='T';
            if(trueCourse || v[20].size()!=4 || course<0 || course>3600 ||
               v[20].find_first_not_of("0123456789")!=string::npos)course=-1;
            if(group=="APPCH" && v[3].empty() && (v[2][0]=='I'||v[2][0]=='L') &&
               !missed && rwy.count(v[4]) && localizer!=loc.end() && course>0 &&
               v[11]=="CF")
                out<<"L "<<v[2]<<' '<<localizer->second<<' '<<(course+5)/10<<'\n';
            auto rw=rwy.find(v[4]);
            int kind=v[6]=="D"?(v[7]=="B"?2:3):v[7]=="C"||v[6]=="E"?11:0;
            Point p=rw!=rwy.end()?rw->second:find(v[4]+":"+v[5],apt,kind,center);
            auto val=[](const string& x){return x.empty()?string("_"):x;};
            out<<group<<' '<<val(v[1])<<' '<<v[2]<<' '<<val(v[3])<<' '<<val(v[4])<<' '
               <<val(v[11])<<' '<<p.lat<<' '<<p.lon<<' '<<val(v[22])<<' '<<altitude(v[23])
               <<' '<<altitude(v[24])<<' '<<(v[26]=="+"?0:std::atoi(v[27].c_str()))<<' '<<missed
               <<' '<<course<<' '<<val(v[9])<<' '<<val(v[21])<<'\n';
        }
        return out.str();
    }
    // Preserve direction and region/type identity at every airway junction.
    string airway(const string& entry,const string& via,const string& exit,Point ref) {
        if(!ident(entry)||!ident(via,10)||!ident(exit)||entry==exit||!route::valid(ref))return "!INVALID ENTRY";
        index();
        auto f=open("earth_awy.dat");string s;
        if(!f)return "!NAV DATA UNAVAILABLE";
        struct Node {string id;Point p;vector<string> next;};
        std::unordered_map<string,Node> graph;
        while(std::getline(f,s)){
            if(s.find(via)==string::npos)continue;
            std::istringstream l(s);string a,ra,b,rb,dir,names;int ta,tb,level,minFL,maxFL;
            if(!(l>>a>>ra>>ta>>b>>rb>>tb>>dir>>level>>minFL>>maxFL>>names))continue;
            auto routes=split(names,'-');
            if(std::find(routes.begin(),routes.end(),via)==routes.end())continue;
            string ak=a+":"+ra,bk=b+":"+rb;
            Point pa=find(ak,"ENRT",ta,ref),pb=find(bk,"ENRT",tb,ref);
            if(!route::valid(pa)||!route::valid(pb))continue;
            ak+=std::to_string(ta);bk+=std::to_string(tb);
            graph.emplace(ak,Node{a,pa,{}});graph.emplace(bk,Node{b,pb,{}});
            if(dir=="N" || dir=="F") graph[ak].next.push_back(bk);
            if(dir=="N" || dir=="B") graph[bk].next.push_back(ak);
        }
        std::queue<string> todo;std::unordered_map<string,string> parent;
        for(const auto& node:graph)if(node.second.id==entry && route::angular(node.second.p,ref)*route::radius<1.0){
            todo.push(node.first);parent[node.first]="";
        }
        vector<string> path;
        while(!todo.empty()){
            auto k=todo.front();todo.pop();
            if(graph[k].id==exit){
                while(!parent[k].empty()){path.push_back(k);k=parent[k];}
                break;
            }
            for(const auto& x:graph[k].next)if(!parent.count(x)){parent[x]=k;todo.push(x);}
        }
        if(path.empty())return "!INVALID AIRWAY";
        std::ostringstream out;out<<std::fixed<<std::setprecision(7);
        for(auto i=path.rbegin();i!=path.rend();++i){
            auto& n=graph[*i];out<<n.id<<' '<<n.p.lat<<' '<<n.p.lon<<'\n';
        }
        return out.str();
    }
    string cycle() const {
        string result;
        for(const auto* file:{"earth_fix.dat","earth_nav.dat","earth_awy.dat"}){
            auto stream=open(file);
            string header;
            if(!std::getline(stream,header) || !std::getline(stream,header))return "UNAVAILABLE";
            const auto start=header.find("data cycle ");
            if(start==string::npos)return "UNAVAILABLE";
            const auto code=header.substr(start+11,4);
            if(code.size()!=4 || code.find_first_not_of("0123456789")!=string::npos)return "UNAVAILABLE";
            if(!result.empty() && result!=code)return "MIXED";
            result=code;
        }
        return result;
    }
    string plan(const string& name) const {
        if(!ident(name,20))return "!INVALID ENTRY";
        std::ifstream f(root+"Output/FMS plans/"+name+".fms");
        if(!f)return "!ROUTE NOT FOUND";
        string line;
        if(!std::getline(f,line)||!std::getline(f,line)||line.find("1100 Version")!=0)return "!INVALID ROUTE";
        std::ostringstream out;out<<std::fixed<<std::setprecision(7);
        int count=-1,seen=0;
        while(std::getline(f,line)){
            std::istringstream row(line);string k,v;
            if(!(row>>k>>v))continue;
            if(k=="NUMENR"){count=std::atoi(v.c_str());if(count>122)return "!ROUTE FULL";continue;}
            if(count<0){
                if(k=="ADEP"||k=="ADES"||k=="CYCLE"||k=="SID"||k=="STAR"||k=="APP"||
                   k=="DEPRWY"||k=="DESRWY"||k=="SIDTRANS"||k=="STARTRANS"||k=="APPTRANS")
                    out<<k<<' '<<v<<'\n';
                continue;
            }
            string via;double alt,lat,lon;
            if(!(row>>via>>alt>>lat>>lon)||!route::valid({lat,lon})||!ident(v,6))return "!INVALID ROUTE";
            out<<"W "<<v<<' '<<via<<' '<<lat<<' '<<lon<<'\n';++seen;
        }
        if(seen!=count || seen<2)return "!INVALID ROUTE";
        out<<"DB "<<cycle()<<'\n';
        return out.str();
    }
    string query(const string& text,Point ref) {
        if(text=="C")return cycle();
        auto a=split(text,' ');
        if(a[0]=="P" && a.size()==2)return procedures(a[1]);
        if(a[0]=="A" && a.size()==4)return airway(a[1],a[2],a[3],ref);
        if(a[0]=="F" && a.size()==2)return plan(a[1]);
        return "!INVALID ENTRY";
    }
};

struct Service {
    XPLMDataRef input{},output{};
    Database db;
    std::thread job;
    std::atomic<bool> done{false};
    string result;
    float serial=0;
    int sent=-1;
    void step(){
        if(!input)input=XPLMFindDataRef("Strato/777/native/v1/fmc_in");
        if(!output)output=XPLMFindDataRef("Strato/777/native/v1/fmc_out");
        float a[52]{};
        if(!input||!output||!XPLMCanWriteDataRef(output)||XPLMGetDatavf(input,a,0,52)!=52||
           XPLMGetDatavf(output,nullptr,0,0)!=620||!std::isfinite(a[0])||a[0]<=0)return;
        if(job.joinable()){
            if(!done.load())return;
            job.join();
        }
        if(a[0]!=serial){
            if(db.root.empty()){
                char base[2048]{};XPLMGetSystemPath(base);db.root=base;
                if(db.root.empty())return;
                db.root+="/";
            }
            string text;
            for(int i=4;i<52 && a[i]>=32 && a[i]<=90;++i)text+=char(a[i]);
            serial=a[0];sent=-1;done=false;
            job=std::thread([this,text,ref=Point{a[2],a[3]}](){result=db.query(text,ref);done=true;});
            return;
        }
        if(!std::isfinite(a[1]) || a[1]<0 || a[1]>8192 || int(a[1])==sent)return;
        constexpr size_t payload=617*3;
        size_t start=size_t(a[1])*payload;
        if(start>=result.size())return;
        float b[620]{};
        b[0]=serial;b[1]=a[1];b[2]=float(result.size());
        for(size_t j=0;j<payload && start+j<result.size();++j)
            b[3+j/3]+=float(static_cast<unsigned char>(result[start+j])<<(8*(j%3)));
        XPLMSetDatavf(output,b,0,620);sent=int(a[1]);
    }
    void reset(){
        if(job.joinable())job.join();
        if(output && XPLMCanWriteDataRef(output)){float empty[620]{};XPLMSetDatavf(output,empty,0,620);}
        db=Database{};result.clear();input=output=nullptr;serial=0;sent=-1;
    }
};
} // namespace ng::fmc
